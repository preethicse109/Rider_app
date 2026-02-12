
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/screens/login_screen.dart';
import 'package:rider_app/screens/wallet_screen.dart';
import 'package:rider_app/screens/privacy_policy_screen.dart';
import 'package:rider_app/screens/terms_conditions_screen.dart';
import 'package:rider_app/screens/activity_screen.dart';
import 'package:rider_app/screens/add_place_screen.dart';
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
      if (mounted) {
        setState(() {
          _isLoadingTrips = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final userName = user?['name'] ?? 'Guest User';
    final userPhone = user?['phone'] ?? 'No phone number';
    final profileImg = user?['profileImage'] ?? "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("My Account", style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchTripCount,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildProfileHeader(userName, userPhone, profileImg),
              const SizedBox(height: 25),
              _buildStatsGrid(),
              const SizedBox(height: 30),
              _buildSectionHeader("Favorites"),
              _buildMenuCard([
                _menuItem(context, icon: Icons.bookmark_rounded, title: "Saved Places", subtitle: "Manage home, work & others", color: Colors.pinkAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPlaceScreen()))),
                _menuItem(context, icon: Icons.notifications_active_rounded, title: "Notifications", subtitle: "Promos & trip updates", color: Colors.orange),
              ]),
              const SizedBox(height: 25),
              _buildSectionHeader("Financials"),
              _buildMenuCard([
                _menuItem(context, icon: Icons.account_balance_wallet_rounded, title: "Wallet", subtitle: "Balance, payment methods", color: Colors.green, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen()))),
                _menuItem(context, icon: Icons.local_offer_rounded, title: "Promos", subtitle: "Coupons & referral codes", color: Colors.purple),
              ]),
              const SizedBox(height: 25),
              _buildSectionHeader("About & Safety"),
              _buildMenuCard([
                 _menuItem(context, icon: Icons.security_rounded, title: "Privacy Policy", subtitle: "Your data is safe with us", color: Colors.blue, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()))),
                 _menuItem(context, icon: Icons.description_rounded, title: "Terms & Conditions", subtitle: "The fine print", color: Colors.blueGrey, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen()))),
                 _menuItem(context, icon: Icons.history_rounded, title: "Ride History", subtitle: "View past trips", color: Colors.blueAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ActivityScreen()))),
              ]),
              const SizedBox(height: 40),
              _buildLogoutButton(context, authProvider),
              const SizedBox(height: 50),
              const Text("Version 1.0.2 • Build 45", style: TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name, String phone, String img) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 40, backgroundImage: NetworkImage(img)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                Text(phone, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.edit_note_rounded, color: Colors.black54)
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            _isLoadingTrips ? "..." : _tripCount.toString(), 
            "Total Trips", 
            Icons.directions_car_filled_rounded, 
            Colors.blueAccent
          )
        ),
      ],
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10, top: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: children),
    );
  }

  Widget _menuItem(BuildContext context, {required IconData icon, required String title, required String subtitle, required Color color, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider auth) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          await auth.logout();
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
          }
        },
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFEBEE), foregroundColor: Colors.red, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        child: const Text("Log Out", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}