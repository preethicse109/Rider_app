import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import 'login_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import '../services/api_service.dart';
import 'complete_profile_screen.dart';
import 'earnings_screen.dart';
import 'ride_history_screen.dart';
import 'qr_code_screen.dart';
import 'package:intl/intl.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'captain_bookings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _hasRefreshed = false;

  @override
  void initState() {
    super.initState();
    _refreshCaptainData();
  }

  Future<void> _refreshCaptainData() async {
    if (_hasRefreshed) return;
    _hasRefreshed = true;
    
    final provider = Provider.of<CaptainProvider>(context, listen: false);
    if (provider.captain != null) {
      try {
        print('Fetching fresh captain data...');
        final updatedData = await ApiService.getCaptainProfile(provider.captain!['_id']);
        print('Received data - numberOfReviews: ${updatedData['numberOfReviews']}, rating: ${updatedData['rating']}');
        await provider.updateCaptainData(updatedData);
        print('Provider updated successfully');
      } catch (e) {
        print('Error refreshing captain data: $e');
      }
    }
  }

  String _getValue(dynamic val) {
    if (val == null || val.toString().trim().isEmpty) return 'N/A';
    return val.toString();
  }

  String _formatDate(dynamic date) {
    if (date == null || date.toString().isEmpty) return 'N/A';
    try {
      if (date is String) {
        return DateFormat('dd MMM, yyyy').format(DateTime.parse(date));
      } else if (date is DateTime) {
        return DateFormat('dd MMM, yyyy').format(date);
      }
      return date.toString().split('T')[0];
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Profile', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<CaptainProvider>(
        builder: (context, provider, child) {
          final captain = provider.captain;
          if (captain == null) return const Center(child: CircularProgressIndicator());

          final List<dynamic> vehicles = captain['vehicles'] ?? [];
          final List<String> types = List<String>.from(captain['captainTypes'] ?? []);
          final bool isRental = types.contains('rental_only');
          
          final String upiId = '${captain['phone']}@fetchride';
          final String upiData = 'upi://pay?pa=$upiId&pn=${captain['name']}&mc=0000&mode=02&purpose=00';
          final String qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=$upiData&color=1B3A57';

          return RefreshIndicator(
            onRefresh: () async {
               final updatedData = await ApiService.getCaptainProfile(captain['_id']);
               await provider.updateCaptainData(updatedData);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header Profile Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 80, height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary.withOpacity(0.1),
                                    image: DecorationImage(
                                      image: _getProfileImageProvider(captain['profileImage']),
                                      fit: BoxFit.cover,
                                      onError: (_, __) {},
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0, right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                    child: const Icon(Icons.check, color: Colors.white, size: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(captain['name'] ?? 'Captain', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                  Text(captain['phone'] ?? '', style: const TextStyle(color: AppColors.textSecondary)),
                                  const SizedBox(height: 12),
                                  _buildCaptainRoles(captain),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                          const Icon(Icons.star, color: Colors.amber, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            captain['numberOfReviews'] != null && captain['numberOfReviews'] > 0 
                                              ? '${captain['rating']} (${captain['numberOfReviews']})' 
                                              : 'No Ratings Yet', 
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (captain['status'] == 'pending' && (captain['licenseNumber'] == null || captain['licenseNumber'].toString().isEmpty)) ...[
                           const SizedBox(height: 20),
                           Container(
                             padding: const EdgeInsets.all(16),
                             decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orange.withOpacity(0.3))),
                             child: Row(
                               children: [
                                 const Icon(Icons.info_outline, color: Colors.orange),
                                 const SizedBox(width: 12),
                                 const Expanded(child: Text("Registration is incomplete. Please finish adding your details.", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                                 const SizedBox(width: 8),
                                 ElevatedButton(
                                   onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) =>  CompleteProfileScreen())),
                                   style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size(80, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                                   child: const Text("Finish", style: TextStyle(fontSize: 12)),
                                 ),
                               ],
                             ),
                           ),
                        ] else if (captain['status'] == 'pending') ...[
                           const SizedBox(height: 20),
                           Container(
                             padding: const EdgeInsets.all(16),
                             decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blue.withOpacity(0.3))),
                             child: Row(
                               children: [
                                 const Icon(Icons.verified_user_outlined, color: Colors.blue),
                                 const SizedBox(width: 12),
                                 const Expanded(child: Text("Verification Pending. You can receive rides once approved.", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                               ],
                             ),
                           ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Financial Hub (Revenue)
                  _buildSectionHeader('Earning Summary'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          'Wallet', 
                          '₹${(captain['walletBalance'] ?? 0.0).toStringAsFixed(1)}', 
                          Icons.account_balance_wallet_outlined,
                          AppColors.primary,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen())),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _statCard(
                          'Earnings', 
                          '₹${(captain['totalEarnings'] ?? 0.0).toStringAsFixed(0)}', 
                          Icons.payments_outlined,
                          Colors.green,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen())),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _statCard(
                          'Trips', 
                          '${captain['totalTrips'] ?? 0}', 
                          Icons.local_taxi_outlined,
                          Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3. Quick Actions (Daily Operations)
                  _buildSectionHeader('Quick Actions'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      children: [
                        _buildOptionTile(Icons.list_alt_rounded, 'Booking Requests', 'View new booking requests', () {
                           Navigator.push(context, MaterialPageRoute(builder: (context) => const CaptainBookingsScreen()));
                        }),
                        _buildOptionTile(Icons.qr_code_2, 'My Payment QR', 'Scan to receive payment', () {
                           Navigator.push(context, MaterialPageRoute(builder: (context) => const QRCodeScreen()));
                        }),
                        _buildOptionTile(Icons.history, 'Trip History', 'View all completed rides', () {
                           Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen()));
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. Business Management (Pricing & Assets)
                  _buildSectionHeader('Business Controls'),
                  const SizedBox(height: 12),
                  
                  // Role Toggle Section: Acting Driver (Pure)
                  if ((captain['captainTypes'] ?? []).contains('acting_driver')) ...[
                    Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: _buildOptionTile(
                        Icons.person_pin_rounded, 
                        'Acting Driver Pricing', 
                        'Manage your personal driving rates', 
                        () => _showPricingHub(context, provider, captain, false, showActing: true),
                        tileColor: AppColors.primary.withOpacity(0.03),
                        showSwitch: true,
                        // ON if serviceType is set AND we are NOT prioritizing self-vehicle
                        switchValue: (captain['serviceType'] != null && captain['serviceType'].toString().isNotEmpty) && 
                                     (!types.contains('acting_driver_self_vehicle') || (captain['activeRoleMode'] == 'pure')),
                        onToggle: (val) {
                          if (val) {
                            final String targetType = (captain['serviceType']?.toString().isNotEmpty == true) ? captain['serviceType'] : 'Car';
                            _handleServiceSwitchOptimistic(provider, targetType, mode: 'pure');
                            _showPricingHub(context, provider, captain, false, showActing: true);
                          } else {
                            _handleServiceSwitchOptimistic(provider, '', mode: '');
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Role Toggle Section: Rental Services
                  if (isRental) ...[
                    Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: _buildOptionTile(
                        Icons.car_rental_rounded, 
                        'Rental Service Pricing', 
                        'Manage your vehicle rental rates', 
                        () => _showPricingHub(context, provider, captain, true, showRental: true),
                        tileColor: Colors.blue.withOpacity(0.03),
                        showSwitch: true,
                        switchValue: (captain['activeRentalTypes'] ?? []).isNotEmpty,
                        onToggle: (val) {
                          if (!val) {
                            _handleRentalToggleOptimistic(provider, '', false, all: true);
                          } else {
                            _showPricingHub(context, provider, captain, true, showRental: true);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Role Toggle Section: Acting Driver with Own Vehicle
                  if (types.contains('acting_driver_self_vehicle')) ...[
                    Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: _buildOptionTile(
                        Icons.drive_eta_rounded, 
                        'Own Vehicle Services', 
                        'Manage your own vehicle services', 
                        () => _showPricingHub(context, provider, captain, false, showSelfVehicle: true),
                        tileColor: Colors.green.withOpacity(0.03),
                        showSwitch: true,
                        // ON if serviceType is set AND we ARE in self-vehicle mode
                        switchValue: (captain['serviceType'] != null && captain['serviceType'].toString().isNotEmpty) && 
                                     (types.contains('acting_driver_self_vehicle') && (captain['activeRoleMode'] != 'pure')),
                        onToggle: (val) {
                          if (val) {
                            final String targetType = (captain['serviceType']?.toString().isNotEmpty == true) ? captain['serviceType'] : 'Car';
                            _handleServiceSwitchOptimistic(provider, targetType, mode: 'self');
                            _showPricingHub(context, provider, captain, false, showSelfVehicle: true);
                          } else {
                            _handleServiceSwitchOptimistic(provider, '', mode: '');
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Assets Section: My Vehicles
                  if (!isActingDriverPure(captain)) ...[
                    Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: _buildOptionTile(
                        Icons.directions_car_filled_rounded, 
                        'My Vehicles', 
                        'View and update your registered vehicles', 
                        () => _showFleetHub(context, provider, isRental),
                        tileColor: Colors.orange.withOpacity(0.03),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),



                  // 7. Security & Legal Hub
                  _buildSectionHeader('Account & Legal'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      children: [
                        _buildOptionTile(Icons.description_outlined, 'Terms & Conditions', 'Our service usage agreement', () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen()));
                        }),
                        _buildOptionTile(Icons.privacy_tip_outlined, 'Privacy Policy', 'How we handle your data', () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()));
                        }),
                        _buildOptionTile(Icons.logout, 'Logout', 'Sign out of your account', () async {
                          await provider.logout();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
                          }
                        }, isDestructive: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Row(children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary))]),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary, size: 20)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)), Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)]),
        ),
      ],
    );
  }

  Widget _buildOptionTile(IconData icon, String title, String subtitle, VoidCallback onTap, {bool isDestructive = false, Color? tileColor, bool showSwitch = false, bool switchValue = false, ValueChanged<bool>? onToggle}) {
    return ListTile(
      tileColor: tileColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      leading: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primary),
      title: Text(title, style: TextStyle(color: isDestructive ? AppColors.error : AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: showSwitch 
        ? Transform.scale(
            scale: 0.8,
            child: Switch(
              value: switchValue,
              onChanged: onToggle,
              activeColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withOpacity(0.3),
            ),
          )
        : const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _showFleetHub(BuildContext context, CaptainProvider provider, bool isRental) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer<CaptainProvider>(
        builder: (context, prov, child) {
          final List<dynamic> vehicles = prov.captain?['vehicles'] ?? [];
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                const Text('My Vehicles', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Manage your registered assets', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 20),
                Expanded(
                  child: vehicles.isEmpty 
                    ? const Center(child: Text('No vehicles added yet'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: vehicles.length,
                        itemBuilder: (context, index) {
                          final v = vehicles[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.directions_car, color: AppColors.primary),
                                    const SizedBox(width: 12),
                                    Text(v['model'] ?? 'Vehicle ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const Spacer(),
                                    Transform.scale(
                                      scale: 0.75,
                                      child: Switch(
                                        value: v['status'] == 'available',
                                        onChanged: (val) => _handleVehicleStatusToggle(prov, v, val),
                                        activeColor: Colors.green,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _handleDeleteVehicle(prov, v),
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: (v['status'] == 'available') ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8)
                                      ),
                                      child: Text(
                                        (v['status'] ?? 'available').toUpperCase(), 
                                        style: TextStyle(
                                          color: (v['status'] == 'available') ? Colors.green : Colors.red,
                                          fontSize: 10, 
                                          fontWeight: FontWeight.bold
                                        )
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                _buildDetailRow(Icons.car_repair, 'Model', v['model'] ?? 'N/A'),
                                const SizedBox(height: 12),
                                _buildDetailRow(Icons.tag, 'Plate', v['plateNumber'] ?? 'N/A'),
                              ],
                            ),
                          );
                        },
                      ),
                ),
                if (isRental) 
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CompleteProfileScreen(startStep: 3))),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Add New Vehicle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showPricingHub(BuildContext context, CaptainProvider provider, Map<String, dynamic> captainSnapshot, bool isRental, {bool showActing = false, bool showRental = false, bool showSelfVehicle = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer<CaptainProvider>(
        builder: (context, provider, child) {
          final captain = provider.captain ?? captainSnapshot;
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Text(
                  showSelfVehicle ? 'Own Vehicle Services' : (showActing ? 'Acting Driver Rates' : 'Rental Service Rates'), 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 8),
                Text(
                  showSelfVehicle ? 'Toggle services for your own vehicle' : (showActing ? 'Set your personal charges per hour/day' : 'Set your vehicle rental charges'), 
                  style: const TextStyle(color: Colors.grey, fontSize: 13)
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        if (showActing) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: Column(
                              children: [
                                _buildServiceItem(context, provider, captain, 'Car', Icons.directions_car),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Bike', Icons.two_wheeler),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Truck', Icons.local_shipping),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Auto', Icons.local_taxi),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (showRental) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: Column(
                              children: [
                                _buildServiceItem(context, provider, captain, 'Car', Icons.directions_car, isRentalMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Bike', Icons.two_wheeler, isRentalMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Truck', Icons.local_shipping, isRentalMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Auto', Icons.local_taxi, isRentalMode: true),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (showSelfVehicle) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: Column(
                              children: [
                                _buildServiceItem(context, provider, captain, 'Car', Icons.directions_car, isSelfMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Bike', Icons.two_wheeler, isSelfMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Truck', Icons.local_shipping, isSelfMode: true),
                                const Divider(),
                                _buildServiceItem(context, provider, captain, 'Auto', Icons.local_taxi, isSelfMode: true),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildServiceItem(BuildContext context, CaptainProvider provider, Map<String, dynamic> captain, String type, IconData icon, {bool isRentalMode = false, bool isSelfMode = false}) {
    final List<dynamic> registeredRaw = captain['registeredServiceTypes'] ?? [];
    final Set<String> registered = registeredRaw.map((e) => e.toString()).toSet();
    if (captain['serviceType'] != null) registered.add(captain['serviceType'].toString());

    final bool isCarRental = isRentalMode && type == 'Car';
    final List<dynamic> vehicles = captain['vehicles'] ?? [];
    final List<dynamic> typeVehicles = vehicles.where((v) => (v['type'] ?? '').toString().toLowerCase() == type.toLowerCase() || (type == 'Car' && (v['type'] ?? '').toString().toLowerCase() == 'cab')).toList();
    final List<dynamic> carVehicles = type.toLowerCase() == 'car' ? typeVehicles : vehicles.where((v) => (v['type'] ?? '').toString().toLowerCase() == 'car' || (v['type'] ?? '').toString().toLowerCase() == 'cab').toList();

    bool isRegistered = registered.contains(type);
    if ((isRentalMode || isSelfMode) && typeVehicles.isNotEmpty) isRegistered = true;

    final List<dynamic> activeRental = captain['activeRentalTypes'] ?? [];
    final bool isActiveActing = !isRentalMode && (captain['serviceType'] == type || captain['serviceType'] == (type == 'Car' ? 'Cab' : type));
    final bool isActiveRental = isRentalMode && activeRental.contains(type);
    final bool isAnyActive = isRentalMode ? isActiveRental : isActiveActing;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isAnyActive ? AppColors.primary.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAnyActive ? AppColors.primary.withOpacity(0.4) : Colors.grey.shade200,
          width: isAnyActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isAnyActive ? AppColors.primary.withOpacity(0.15) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon, 
                  color: isAnyActive ? AppColors.primary : (isRegistered ? Colors.grey.shade600 : Colors.grey.shade400), 
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type, 
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16, 
                        color: isAnyActive ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (isAnyActive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ACTIVE NOW',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else if (isRegistered)
                          const Text(
                            'Tap to activate',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        else
                          const Text(
                            'Not registered',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if ((isRegistered || isAnyActive) && !isCarRental && !isSelfMode) ...[
                          const SizedBox(width: 8),
                          _buildFareBadge(captain, type, isRental: isRentalMode),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isRegistered) ...[
                if (!isCarRental && !isSelfMode)
                  IconButton(
                    onPressed: () => _handleEditFare(provider, type),
                    icon: const Icon(Icons.edit_note_rounded, size: 26),
                    color: Colors.blue,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                const SizedBox(width: 8),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: isAnyActive,
                    onChanged: (value) {
                      if (isRentalMode) {
                        _handleRentalToggleOptimistic(provider, type, value);
                      } else {
                        _handleServiceSwitchOptimistic(provider, value ? type : '', mode: isSelfMode ? 'self' : 'pure');
                      }
                    },
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                  ),
                ),
              ] else
                IconButton(
                  onPressed: () => _handleServiceRegistration(provider, type),
                  icon: const Icon(Icons.add_circle_outline),
                  color: Colors.orange,
                  iconSize: 28,
                  tooltip: 'Add $type',
                ),
            ],
          ),
          if (isCarRental && isAnyActive && carVehicles.isNotEmpty) ...[
            const Divider(height: 24),
            ...carVehicles.map((v) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.minor_crash_rounded, color: Colors.blue, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v['model'] ?? 'Unknown Model', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(v['plateNumber'] ?? '-', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                      ],
                    ),
                  ),
                  _buildVehicleFareBadge(v),
                  const SizedBox(width: 8),
                  Transform.scale(
                    scale: 0.7,
                    child: Switch(
                      value: v['status'] == 'available',
                      onChanged: (val) => _handleVehicleStatusToggle(provider, v, val),
                      activeColor: Colors.green,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _handleEditVehicleFare(provider, v),
                    icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => _handleDeleteVehicle(provider, v),
                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 22),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            )).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildFareBadge(Map<String, dynamic> captain, String type, {bool isRental = false}) {
    final List<dynamic> fares = captain['serviceFares'] ?? [];
    final fareData = fares.firstWhere(
      (f) => f['serviceType'].toString() == type,
      orElse: () => null,
    );

    if (fareData == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '₹${fareData['fare']}/${fareData['unit'] ?? (isRental ? 'day' : 'hr')}',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildVehicleFareBadge(Map<String, dynamic> vehicle) {
    if (vehicle['rentalFare'] == null || vehicle['rentalFare'] == 0) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '₹${vehicle['rentalFare']}/${vehicle['rentalUnit'] ?? 'day'}',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _handleEditVehicleFare(CaptainProvider provider, Map<String, dynamic> vehicle) async {
    final fareController = TextEditingController(text: (vehicle['rentalFare'] ?? 0).toString());
    String fareUnit = vehicle['rentalUnit'] ?? 'day';
    final String vehicleLabel = "${vehicle['model']} (${vehicle['plateNumber']})";

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Rental Fare: $vehicleLabel'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Set rental price for this specific vehicle:'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: fareController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        prefixText: '₹ ',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: fareUnit,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'hr', child: Text('/ hr')),
                            DropdownMenuItem(value: 'day', child: Text('/ day')),
                          ],
                          onChanged: (val) => setDialogState(() => fareUnit = val!),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

      final List<dynamic> vehicles = List.from(provider.captain!['vehicles'] ?? []);
      final int index = vehicles.indexWhere((v) => v['_id'] == vehicle['_id']);
      
      if (index != -1) {
        vehicles[index] = {
          ...vehicles[index],
          'rentalFare': double.tryParse(fareController.text) ?? 0,
          'rentalUnit': fareUnit
        };
      }

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'vehicles': vehicles
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fare updated for $vehicleLabel')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  Future<void> _handleVehicleStatusToggle(CaptainProvider provider, Map<String, dynamic> vehicle, bool isAvailable) async {
    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

      final List<dynamic> vehicles = List.from(provider.captain!['vehicles'] ?? []);
      final int index = vehicles.indexWhere((v) => v['_id'] == vehicle['_id']);
      
      if (index != -1) {
        vehicles[index] = {
          ...vehicles[index],
          'status': isAvailable ? 'available' : 'busy'
        };
      }

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'vehicles': vehicles
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${vehicle['model']} is now ${isAvailable ? 'Available' : 'Unavailable'}")));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
    }
  }

  Future<void> _handleDeleteVehicle(CaptainProvider provider, Map<String, dynamic> vehicle) async {
    final String vehicleLabel = "${vehicle['model']} (${vehicle['plateNumber']})";
    
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle?'),
        content: Text('Are you sure you want to remove $vehicleLabel from your fleet? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

      final List<dynamic> vehicles = List.from(provider.captain!['vehicles'] ?? []);
      vehicles.removeWhere((v) => v['_id'] == vehicle['_id']);

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'vehicles': vehicles
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$vehicleLabel removed')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  Future<void> _handleEditFare(CaptainProvider provider, String type) async {
    final List<dynamic> fares = provider.captain!['serviceFares'] ?? [];
    final fareData = fares.firstWhere(
      (f) => f['serviceType'].toString() == type,
      orElse: () => null,
    );

    final fareController = TextEditingController(text: fareData != null ? fareData['fare'].toString() : '');
    String fareUnit = fareData != null ? (fareData['unit'] ?? 'hr') : 'hr';

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Update Fare for $type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Set your new acting driver charges:'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: fareController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        prefixText: '₹ ',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: fareUnit,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'hr', child: Text('/ hr')),
                            DropdownMenuItem(value: 'day', child: Text('/ day')),
                          ],
                          onChanged: (val) => setDialogState(() => fareUnit = val!),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

      final Map<String, dynamic> faresMap = {
        for (var f in fares) f['serviceType'].toString(): f
      };
      
      faresMap[type] = {
        'serviceType': type,
        'fare': double.tryParse(fareController.text) ?? 0,
        'unit': fareUnit
      };
      
      final List<Map<String, dynamic>> finalServiceFares = faresMap.values.map((e) => Map<String, dynamic>.from(e)).toList();

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'serviceFares': finalServiceFares
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fare updated for $type')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  Future<void> _handleRentalToggle(CaptainProvider provider, String type, bool value) async {
    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
      
      final List<dynamic> currentActive = List.from(provider.captain!['activeRentalTypes'] ?? []);
      if (value) {
        if (!currentActive.contains(type)) currentActive.add(type);
      } else {
        currentActive.remove(type);
      }

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'activeRentalTypes': currentActive
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rental for $type ${value ? 'enabled' : 'disabled'}')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  // --- Optimistic Handlers for Better Speed ---

  Future<void> _handleServiceSwitchOptimistic(CaptainProvider provider, String type, {String? mode}) async {
    final oldData = Map<String, dynamic>.from(provider.captain!);
    try {
      // 1. Optimistic Update
      provider.optimisticUpdate({
        'serviceType': type,
        if (mode != null) 'activeRoleMode': mode,
        'isOnline': type.isNotEmpty
      });

      // 2. API Call in background
      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'serviceType': type,
        if (mode != null) 'activeRoleMode': mode,
        'isOnline': type.isNotEmpty
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        String msg = 'Service updated';
        if (type.isEmpty) {
          msg = 'You are now Offline';
        } else {
          if (mode == 'pure') {
            msg = 'Acting Driver Mode Active ($type)';
          } else if (mode == 'self') {
            msg = 'Own Vehicle Mode Active ($type)';
          } else {
            msg = 'Switched to $type successfully';
          }
        }
        
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
            backgroundColor: type.isEmpty ? Colors.grey[800] : AppColors.primary,
            duration: const Duration(seconds: 2),
          )
        );
      }
    } catch (e) {
      // Revert on error
      provider.updateCaptainData(oldData);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to switch: $e')));
    }
  }

  Future<void> _handleRentalToggleOptimistic(CaptainProvider provider, String type, bool value, {bool all = false}) async {
    final oldData = Map<String, dynamic>.from(provider.captain!);
    try {
      final List<dynamic> currentActive = List.from(provider.captain!['activeRentalTypes'] ?? []);
      if (all) {
        currentActive.clear();
      } else {
        if (value) {
          if (!currentActive.contains(type)) currentActive.add(type);
        } else {
          currentActive.remove(type);
        }
      }

      // 1. Optimistic Update
      provider.optimisticUpdate({'activeRentalTypes': currentActive});

      // 2. API Call
      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {'activeRentalTypes': currentActive});
      await provider.updateCaptainData(updatedData);

      if (mounted) {
        String msg = all ? 'All rental services disabled' : 'Rental for $type ${value ? 'enabled' : 'disabled'}';
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.blue,
            duration: const Duration(seconds: 2),
          )
        );
      }
    } catch (e) {
      provider.updateCaptainData(oldData);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  Future<void> _handleVehicleStatusToggleOptimistic(CaptainProvider provider, Map<String, dynamic> vehicle, bool isAvailable) async {
    final oldData = Map<String, dynamic>.from(provider.captain!);
    try {
      final List<dynamic> vehicles = List.from(provider.captain!['vehicles'] ?? []);
      final int index = vehicles.indexWhere((v) => v['_id'] == vehicle['_id']);
      if (index != -1) {
        vehicles[index] = {...vehicles[index], 'status': isAvailable ? 'available' : 'busy'};
      }

      // 1. Optimistic Update
      provider.optimisticUpdate({'vehicles': vehicles});

      // 2. API Call
      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {'vehicles': vehicles});
      await provider.updateCaptainData(updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${vehicle['model']} is now ${isAvailable ? 'Available' : 'Busy'}'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: isAvailable ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 2),
          )
        );
      }
    } catch (e) {
      provider.updateCaptainData(oldData);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
    }
  }

  Future<void> _handleServiceRegistration(CaptainProvider provider, String type) async {
    final fareController = TextEditingController();
    String fareUnit = 'hr';

    // 1. Fare & Confirmation Dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Register as Acting Driver for $type?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Do you confirm that you have a valid license and experience to drive a $type? This will be added to your profile.'),
              const SizedBox(height: 20),
              const Text('Enter your fare amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: fareController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        prefixText: '₹ ',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: fareUnit,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'hr', child: Text('/ hr')),
                            DropdownMenuItem(value: 'day', child: Text('/ day')),
                          ],
                          onChanged: (val) => setDialogState(() => fareUnit = val!),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (fareController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter fare amount')));
                  return;
                }
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
      
      final List<dynamic> currentRegisteredRaw = provider.captain!['registeredServiceTypes'] ?? [];
      final Set<String> registeredSet = currentRegisteredRaw.map((e) => e.toString()).toSet();
      
      // Ensure current active serviceType is preserved in the list
      if (provider.captain!['serviceType'] != null) {
        registeredSet.add(provider.captain!['serviceType'].toString());
      }

      // Add new type
      registeredSet.add(type);

      final updatedList = registeredSet.toList();

      // Prepare Service Fares
      final List<dynamic> existingFares = provider.captain!['serviceFares'] ?? [];
      final Map<String, dynamic> faresMap = {
        for (var f in existingFares) f['serviceType'].toString(): f
      };
      
      // Add newly registered service fare
      faresMap[type] = {
        'serviceType': type,
        'fare': double.tryParse(fareController.text) ?? 0,
        'unit': fareUnit
      };
      
      final List<Map<String, dynamic>> finalServiceFares = faresMap.values.map((e) => Map<String, dynamic>.from(e)).toList();

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'registeredServiceTypes': updatedList,
        'serviceType': type, // Automatically switch to the newly registered category
        'serviceFares': finalServiceFares
      });
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Successfully added $type to your services')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to register: $e')));
    }
  }

  bool isActingDriverPure(Map<String, dynamic> captain) {
    if (captain['captainTypes'] == null) return false;
    final List types = captain['captainTypes'];
    bool hasActing = types.contains('acting_driver');
    bool hasOwnership = types.contains('acting_driver_self_vehicle') || types.contains('rental_only');
    return hasActing && !hasOwnership;
  }

  ImageProvider _getProfileImageProvider(String? source) {
    if (source == null || source.isEmpty || source == '[IMAGE]') {
      return const NetworkImage('https://cdn-icons-png.flaticon.com/512/3135/3135715.png');
    }
    try {
      if (source.startsWith('http')) {
        return NetworkImage(source);
      }
      final clean = source.split(',').last.replaceAll('\n', '').trim();
      return MemoryImage(base64Decode(clean));
    } catch (e) {
      debugPrint("Profile image error: $e");
      return const NetworkImage('https://cdn-icons-png.flaticon.com/512/3135/3135715.png');
    }
  }
  Widget _buildCaptainRoles(Map<String, dynamic> captain) {
    final List<dynamic> types = captain['captainTypes'] ?? [];
    final List<dynamic> vehicles = captain['vehicles'] ?? [];
    final String? serviceType = captain['serviceType']?.toString().isNotEmpty == true ? captain['serviceType'].toString() : null;
    final String? activeRoleMode = captain['activeRoleMode']?.toString().isNotEmpty == true ? captain['activeRoleMode'].toString() : null;
    final List<dynamic> activeRentals = captain['activeRentalTypes'] ?? [];
    
    List<Widget> badges = [];

    // 1. Active Status Badge (Most Important)
    if (serviceType != null || activeRentals.isNotEmpty) {
      String activeLabel = 'ACTIVE';
      if (activeRoleMode == 'pure') activeLabel = 'ACTING';
      else if (activeRoleMode == 'self') activeLabel = 'OWN VEHICLE';
      else if (activeRentals.isNotEmpty) activeLabel = 'RENTAL';

      badges.add(_roleBadge(
        '$activeLabel: ${serviceType ?? activeRentals.join(', ')}', 
        AppColors.primary, 
        Icons.verified_rounded
      ));
    } else {
      badges.add(_roleBadge('OFFLINE', Colors.grey, Icons.power_settings_new_rounded));
    }

    // 2. Registered Role Badges (Secondary)
    if (types.contains('acting_driver')) {
      badges.add(_roleBadge('Acting Driver', Colors.purple.withOpacity(0.8), Icons.person_pin_circle_outlined));
    }
    if (types.contains('acting_driver_self_vehicle')) {
      badges.add(_roleBadge('Own Vehicle', Colors.teal.withOpacity(0.8), Icons.drive_eta));
    }
    if (types.contains('rental_only')) {
      badges.add(_roleBadge('Fleet Provider', Colors.orange.withOpacity(0.8), Icons.car_rental));
    }

    if (badges.isEmpty) return const SizedBox();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: badges,
    );
  }

  Widget _roleBadge(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
