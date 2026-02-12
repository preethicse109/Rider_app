
import 'package:flutter/material.dart';
import 'dart:io';
import '../utils/app_colors.dart';

class RentalManagementScreen extends StatefulWidget {
  const RentalManagementScreen({super.key});

  @override
  State<RentalManagementScreen> createState() => _RentalManagementScreenState();
}

class _RentalManagementScreenState extends State<RentalManagementScreen> {
  final List<Map<String, dynamic>> _rentals = [
    {
      'name': 'Toyota Camry 2023',
      'plate': 'KA 01 MG 1234',
      'price': 2500,
      'status': 'available',
      'image': 'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=800&q=80',
    },
    {
      'name': 'Maruti Swift 2022',
      'plate': 'KA 05 AB 5678',
      'price': 1200,
      'status': 'rented',
      'image': 'https://images.unsplash.com/photo-1590362891991-f776e747a588?w=800&q=80',
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: _rentals.length,
                itemBuilder: (context, index) => _buildRentalCard(_rentals[index]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Vehicle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  Widget _buildRentalCard(Map<String, dynamic> vehicle) {
    bool isAvailable = vehicle['status'] == 'available';
    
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
                Image.network(vehicle['image'], height: 180, width: double.infinity, fit: BoxFit.cover),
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
                      vehicle['status'].toUpperCase(),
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
                    Text(vehicle['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('₹${vehicle['price']}/day', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(vehicle['plate'], style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Available for Rent', style: TextStyle(fontWeight: FontWeight.w600)),
                        value: isAvailable,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            vehicle['status'] = val ? 'available' : 'busy';
                          });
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
