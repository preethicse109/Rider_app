import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import 'login_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import '../services/api_service.dart';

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

          final vehicleInfo = captain['vehicleInfo'] ?? {};

          return SingleChildScrollView(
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
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withOpacity(0.1),
                              image: const DecorationImage(
                                image: NetworkImage('https://i.pravatar.cc/150?u=captain'),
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
                                    Builder(
                                      builder: (context) {
                                        final numReviews = captain['numberOfReviews'] ?? 0;
                                        final rating = captain['rating'] ?? 5.0;
                                        print('Profile - Reviews: $numReviews, Rating: $rating');
                                        return Text(
                                          numReviews > 0 ? '$rating ($numReviews)' : 'No Ratings Yet', 
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)
                                        );
                                      }
                                    ),
                                ],
                              ),
                            ),
                            if (captain['totalTrips'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text('${captain['totalTrips']} Trips', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Vehicle Section
                _buildSectionHeader('Vehicle Information'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      _buildDetailRow(Icons.directions_car, 'Model', vehicleInfo['model'] ?? 'N/A'),
                      const Divider(height: 32),
                      _buildDetailRow(Icons.numbers, 'Plate Number', vehicleInfo['plateNumber'] ?? 'N/A'),
                      const Divider(height: 32),
                      _buildDetailRow(Icons.category, 'Type', vehicleInfo['type'] ?? 'N/A'),
                      
                      // Also show UPI if available
                      if (captain['bankDetails']?['upiId'] != null) ...[
                         const Divider(height: 32),
                         _buildDetailRow(Icons.qr_code, 'UPI ID', captain['bankDetails']['upiId']),
                      ]
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Account Settings
                _buildSectionHeader('Account'),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      _buildOptionTile(Icons.history, 'Trip History', 'View your past earnings', () {}),
                      _buildOptionTile(Icons.security, 'Security', 'Change password, 2FA', () {}),
                    ],
                  ),
                ),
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
              ],
            ),
          );
        },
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
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)), Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))]),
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
