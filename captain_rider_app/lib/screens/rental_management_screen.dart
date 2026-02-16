import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import '../utils/app_colors.dart';
import 'package:provider/provider.dart';
import '../providers/captain_provider.dart';
import '../services/api_service.dart';
import 'complete_profile_screen.dart';

class RentalManagementScreen extends StatefulWidget {
  const RentalManagementScreen({super.key});

  @override
  State<RentalManagementScreen> createState() => _RentalManagementScreenState();
}

class _RentalManagementScreenState extends State<RentalManagementScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshCaptainData();
    });
  }

  Future<void> _refreshCaptainData() async {
    final provider = Provider.of<CaptainProvider>(context, listen: false);
    if (provider.captain?['_id'] != null) {
      try {
        final updatedData = await ApiService.getCaptainProfile(provider.captain!['_id']);
        await provider.updateCaptainData(updatedData);
      } catch (e) {
        debugPrint("Error refreshing rental data: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Consumer<CaptainProvider>(
          builder: (context, provider, child) {
            final captain = provider.captain;
            if (captain == null) return const Center(child: CircularProgressIndicator());
            
            final List<dynamic> vehicles = captain['vehicles'] ?? [];
            final rentalVehicles = vehicles; // Show all for now, or filter if needed

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Expanded(
                  child: rentalVehicles.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(24),
                        itemCount: rentalVehicles.length,
                        itemBuilder: (context, index) => _buildRentalCard(rentalVehicles[index], provider),
                      ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
            // Navigate to add vehicle flow (re-using profile completion step 4)
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CompleteProfileScreen(startStep: 4)));
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Vehicle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
      return Center(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                  Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text("No vehicles in your fleet", style: TextStyle(color: Colors.grey[500], fontSize: 18)),
              ],
          ),
      );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rental Fleet',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -1),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage and track your rental vehicles',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildRentalImage(String? imageSource) {
    if (imageSource == null || imageSource.isEmpty || imageSource == '[IMAGE]') {
      return Container(
        height: 180,
        width: double.infinity,
        color: Colors.grey[100],
        child: Icon(Icons.directions_car, size: 60, color: Colors.grey[400]),
      );
    }
    
    try {
      if (imageSource.startsWith('http')) {
        return Image.network(
           imageSource, 
           height: 180, 
           width: double.infinity, 
           fit: BoxFit.cover,
           errorBuilder: (_,__,___) => Container(height: 180, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
        );
      }
      
      // Assume Base64
      final clean = imageSource.split(',').last.replaceAll('\n', '').trim();
      return Image.memory(
          base64Decode(clean), 
          height: 180, 
          width: double.infinity, 
          fit: BoxFit.cover,
          errorBuilder: (_,__,___) => Container(height: 180, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
      );
    } catch (e) {
      return Container(height: 180, color: Colors.grey[200], child: const Icon(Icons.error, color: Colors.red));
    }
  }

  Widget _buildRentalCard(Map<String, dynamic> vehicle, CaptainProvider provider) {
    bool isAvailable = (vehicle['status'] ?? 'available') == 'available';
    
    // Determine image to show
    String? imageUrl = vehicle['vehicleFrontImage'];
    if (imageUrl == null || imageUrl.isEmpty || imageUrl == '[IMAGE]') {
        imageUrl = vehicle['rcImage']; // Fallback to RC
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Stack(
              children: [
                _buildRentalImage(imageUrl),
                
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isAvailable ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      (vehicle['status'] ?? 'available').toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(vehicle['model'] ?? 'Unknown Model', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    // Price might not be in vehicle data yet, use placeholder or implement pricing later
                    Text('₹${vehicle['pricePerDay'] ?? 2000}/day', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(vehicle['plateNumber'] ?? 'No Plate', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Available for Rent', style: TextStyle(fontWeight: FontWeight.w600)),
                        value: isAvailable,
                        activeColor: AppColors.primary,
                        onChanged: (val) async {
                          try {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const Center(child: CircularProgressIndicator()),
                            );

                            // 1. Fetch FRESH data from server to avoid overwriting images with [IMAGE] placeholders
                            final freshData = await ApiService.getCaptainProfile(provider.captain!['_id']);
                            final List<dynamic> vehicles = List.from(freshData['vehicles'] ?? []);
                            
                            // 2. Find vehicle by plate number
                            final vIndex = vehicles.indexWhere((v) => v['plateNumber'] == vehicle['plateNumber']);
                            
                            if (vIndex != -1) {
                              vehicles[vIndex]['status'] = val ? 'available' : 'unavailable';
                              
                              // 3. Update on server
                              final updatedCaptain = await ApiService.updateCaptainStatus(
                                provider.captain!['_id'], 
                                {'vehicles': vehicles},
                              );
                              
                              Navigator.pop(context); // Close loading
                              await provider.updateCaptainData(updatedCaptain);
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(val ? 'Vehicle is now active for rent' : 'Vehicle is now unavailable'),
                                  backgroundColor: val ? Colors.green : Colors.orange,
                                ),
                              );
                            } else {
                              Navigator.pop(context);
                              throw Exception("Vehicle not found in your fleet.");
                            }
                          } catch (e) {
                            if (Navigator.canPop(context)) Navigator.pop(context); // Close loading if open
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error updating status: $e')),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
