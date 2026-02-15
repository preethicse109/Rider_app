
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/screens/login_screen.dart';
import 'package:rider_app/screens/wallet_screen.dart';
import 'package:rider_app/screens/privacy_policy_screen.dart';
import 'package:rider_app/screens/terms_conditions_screen.dart';
import 'package:rider_app/screens/activity_screen.dart';
import 'package:rider_app/screens/add_place_screen.dart';
import 'package:rider_app/screens/add_place_screen.dart';
import 'package:rider_app/screens/my_bookings_screen.dart';
import 'package:rider_app/services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tripCount = 0;
  bool _isLoadingTrips = true;

  @override
  void initState() {
    super.initState();
    _fetchTripCount();
  }

  Future<void> _fetchTripCount() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?['_id'];
      if (userId != null) {
        final rides = await ApiService.getRiderRides(userId);
        if (mounted) {
          setState(() {
            _tripCount = rides.length;
            _isLoadingTrips = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingTrips = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final userName = user?['name'] ?? 'User';
    final userPhone = user?['phone'] ?? '---';
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text("Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 20)),
        actions: [
          IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.black54), onPressed: () => _handleLogout(authProvider)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchTripCount,
        color: Colors.amber,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              
              // Simple Professional Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.grey.shade100,
                    child: const Icon(Icons.person, size: 35, color: Colors.blueGrey),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87)),
                        const SizedBox(height: 2),
                        Text(userPhone, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      _isLoadingTrips ? "..." : "$_tripCount TRIPS",
                      style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  )
                ],
              ),
              
              const SizedBox(height: 30),
              
              _buildCompactSection("PREFERENCES", [
                _profileItem(Icons.bookmark_outline_rounded, "Saved Places", "Home, Work & More", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPlaceScreen()))),
                _profileItem(Icons.calendar_month_outlined, "My Bookings", "Upcoming & Past Bookings", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()))),
                _profileItem(Icons.history_rounded, "Activity", "Your past trips", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ActivityScreen()))),
              ]),

              const SizedBox(height: 20),

              _buildCompactSection("PAYMENTS", [
                _profileItem(Icons.account_balance_wallet_outlined, "Wallet", "Balance & Methods", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen()))),
                _profileItem(Icons.local_offer_outlined, "Offers", "Promo codes & Coupons", () {}),
              ]),

              const SizedBox(height: 20),

              _buildCompactSection("SUPPORT", [
                _profileItem(Icons.shield_outlined, "Privacy Policy", "Data protection details", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()))),
                _profileItem(Icons.assignment_outlined, "Terms of Service", "Usage guidelines", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen()))),
              ]),
              
              const SizedBox(height: 40),
              
              const Text("App Version 1.0.5", style: TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _profileItem(IconData icon, String title, String sub, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: Colors.black87, size: 22),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(sub, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
    );
  }

  void _handleLogout(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Log Out?"),
        content: const Text("Are you sure you want to sign out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
              }
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
