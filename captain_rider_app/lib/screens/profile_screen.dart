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
                                      image: captain['profileImage'] != null 
                                        ? NetworkImage(captain['profileImage']) 
                                        : const NetworkImage('https://cdn-icons-png.flaticon.com/512/3135/3135715.png'),
                                      fit: BoxFit.cover,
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

                  // Personal Details Section
                  _buildSectionHeader('Identity & Residence'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Column(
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
                  const SizedBox(height: 24),

                  const SizedBox(height: 24),

                  // Vehicle Fleet Section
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
                  if (isRental) ...[
                    const SizedBox(height: 12),
                    _buildOptionTile(Icons.add_circle_outline, 'Register Another Vehicle', 'Expand your rental fleet', () {
                       Navigator.push(context, MaterialPageRoute(builder: (context) => const CompleteProfileScreen(startStep: 3)));
                    }),
                  ],
                  const SizedBox(height: 24),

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
}
