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
          final bool isRental = (captain['captainTypes'] ?? []).contains('rental_only') || (captain['captainTypes'] ?? []).contains('acting_driver_self_vehicle');
          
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
                                  const SizedBox(height: 8),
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

                  // Financial Activity Section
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
                          'Total Rides', 
                          '${captain['totalTrips'] ?? 0}', 
                          Icons.local_taxi_outlined,
                          Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions (QR, History)
                  _buildSectionHeader('Menu Activity'),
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
                        _buildOptionTile(Icons.bar_chart, 'Earnings & Payouts', 'Track your income activity', () {
                           Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen()));
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Personal Details Section (Collapsible)
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: _buildSectionHeader('Identity & Residence'),
                        initiallyExpanded: false,
                        childrenPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                        children: [
                          _buildDetailRow(Icons.calendar_month, 'Date of Birth', _formatDate(captain['dob'])),
                          const Divider(height: 32),
                          _buildDetailRow(Icons.person_pin, 'Gender', _getValue(captain['gender']).toUpperCase()),
                          const Divider(height: 32),
                          _buildDetailRow(Icons.bloodtype, 'Blood Group', _getValue(captain['bloodGroup'])),
                          const Divider(height: 32),
                          _buildDetailRow(Icons.location_on, 'Current Address', _getValue(captain['address']?['current'])),
                          const Divider(height: 32),
                          _buildDetailRow(Icons.home_work, 'Permanent Address', _getValue(captain['address']?['permanent'])),
                          const Divider(height: 32),
                          _buildDetailRow(Icons.badge, 'License ID', _getValue(captain['licenseNumber'])),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Vehicle Fleet Section
                  if (!isActingDriverPure(captain)) ...[
                    _buildSectionHeader('Your Fleet'),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: vehicles.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final v = vehicles[index];
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.directions_car, color: AppColors.primary),
                                  const SizedBox(width: 12),
                                  Text('Vehicle ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text(v['status']?.toUpperCase() ?? 'ACTIVE', style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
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
                    const SizedBox(height: 24),
                  ],
                  if (isRental) ...[
                    const SizedBox(height: 12),
                    _buildOptionTile(Icons.add_circle_outline, 'Register Another Vehicle', 'Expand your rental fleet', () {
                       Navigator.push(context, MaterialPageRoute(builder: (context) => const CompleteProfileScreen(startStep: 3)));
                    }),
                  ],
                  const SizedBox(height: 24),

                  // Acting Driver Services Section
                  if ((captain['captainTypes'] ?? []).contains('acting_driver') || (captain['captainTypes'] ?? []).contains('acting_driver_self_vehicle')) ...[
                    _buildSectionHeader('Acting Driver Services'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        children: [
                          _buildServiceItem(context, provider, captain, 'Car', Icons.directions_car),
                          const Divider(),
                          _buildServiceItem(context, provider, captain, 'Bike', Icons.two_wheeler),
                          const Divider(),
                          _buildServiceItem(context, provider, captain, 'Truck', Icons.local_shipping),
                           const Divider(),
                          _buildServiceItem(context, provider, captain, 'Auto', Icons.local_taxi), // Added Auto as well
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Legal Section
                  _buildSectionHeader('Legal'),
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

  Widget _buildOptionTile(IconData icon, String title, String subtitle, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? AppColors.error : AppColors.textPrimary),
      title: Text(title, style: TextStyle(color: isDestructive ? AppColors.error : AppColors.textPrimary, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildServiceItem(BuildContext context, CaptainProvider provider, Map<String, dynamic> captain, String type, IconData icon) {
    // Merge registered types with current active service type
    final List<dynamic> registeredRaw = captain['registeredServiceTypes'] ?? [];
    final Set<String> registered = registeredRaw.map((e) => e.toString()).toSet();
    if (captain['serviceType'] != null) {
      registered.add(captain['serviceType'].toString());
    }

    final bool isRegistered = registered.contains(type);
    final bool isActive = captain['serviceType'] == type;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.primary.withOpacity(0.4) : Colors.grey.shade200,
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive ? [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ] : [],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary.withOpacity(0.15) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon, 
              color: isActive ? AppColors.primary : (isRegistered ? Colors.grey.shade600 : Colors.grey.shade400), 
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
                    color: isActive ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (isActive)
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
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isRegistered)
            Transform.scale(
              scale: 0.9,
              child: Switch(
                value: isActive,
                onChanged: isActive ? null : (value) {
                  if (value) {
                    _handleServiceSwitch(provider, type);
                  }
                },
                activeColor: Colors.white,
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey.shade300,
              ),
            )
          else
            IconButton(
              onPressed: () => _handleServiceRegistration(provider, type),
              icon: const Icon(Icons.add_circle_outline),
              color: AppColors.primary,
              iconSize: 28,
              tooltip: 'Add $type',
            ),
        ],
      ),
    );
  }

  Future<void> _handleServiceSwitch(CaptainProvider provider, String type) async {
    try {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
      
      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {'serviceType': type});
      await provider.updateCaptainData(updatedData);
      
      if (mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Switched to acting driver for $type')));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to switch: $e')));
    }
  }

  Future<void> _handleServiceRegistration(CaptainProvider provider, String type) async {
    // 1. Confirmation Dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Register as Acting Driver for $type?'),
        content: Text('Do you confirm that you have a valid license and experience to drive a $type? This will be added to your profile.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Confirm'),
          ),
        ],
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

      final updatedData = await ApiService.updateCaptainStatus(provider.captain!['_id'], {
        'registeredServiceTypes': updatedList,
        'serviceType': type // Automatically switch to the newly registered category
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
}