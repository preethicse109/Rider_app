
import 'package:flutter/material.dart';
import 'package:rider_app/screens/login_screen.dart';
import 'package:rider_app/screens/wallet_screen.dart';
import 'package:rider_app/screens/privacy_policy_screen.dart';
import 'package:rider_app/screens/terms_conditions_screen.dart';
import 'package:rider_app/screens/activity_screen.dart';
import 'package:rider_app/screens/add_place_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Off-white background
      appBar: AppBar(
        title: const Text("My Account", style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false, // Don't show back button if it's a tab
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: IconButton(
              onPressed: () {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Settings not implemented yet")));
              },
              icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // 1. Profile Component
            _buildProfileHeader(),

            const SizedBox(height: 25),

            // 2. Quick Stats
            _buildStatsGrid(context),

            const SizedBox(height: 30),

            // 3. Menu Options
            _buildSectionHeader("Favorites"),
            _buildMenuCard([
              _menuItem(
                context, 
                icon: Icons.bookmark_rounded, 
                title: "Saved Places", 
                subtitle: "Manage home, work & others", 
                color: Colors.pinkAccent,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPlaceScreen())),
              ),
              _menuItem(
                context, 
                icon: Icons.notifications_active_rounded, 
                title: "Notifications", 
                subtitle: "Promos & trip updates", 
                color: Colors.orange,
              ),
            ]),

            const SizedBox(height: 25),
            _buildSectionHeader("Financials"),
            _buildMenuCard([
              _menuItem(
                context, 
                icon: Icons.account_balance_wallet_rounded, 
                title: "Wallet", 
                subtitle: "Balance, payment methods", 
                color: Colors.green,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen())),
              ),
              _menuItem(
                context, 
                icon: Icons.local_offer_rounded, 
                title: "Promos", 
                subtitle: "Coupons & referral codes", 
                color: Colors.purple,
              ),
            ]),

            const SizedBox(height: 25),
            _buildSectionHeader("Support & Legal"),
            _buildMenuCard([
              _menuItem(
                context, 
                icon: Icons.help_center_rounded, 
                title: "Help Center", 
                subtitle: "Get support for your trips", 
                color: Colors.blue,
              ),
               _menuItem(
                context, 
                icon: Icons.privacy_tip_rounded, 
                title: "Privacy", 
                subtitle: "Data usage & controls", 
                color: Colors.blueGrey,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen())),
              ),
              _menuItem(
                context, 
                icon: Icons.description_rounded, 
                title: "Terms", 
                subtitle: "Legal constraints", 
                color: Colors.blueGrey,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen())),
              ),
            ]),

            const SizedBox(height: 40),

            // 4. Logout
             _buildLogoutButton(context),

             const SizedBox(height: 50),
             const Text("Version 1.0.2 • Build 45", style: TextStyle(color: Colors.grey, fontSize: 11)),
             const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[100],
                  image: const DecorationImage(
                    image: NetworkImage("https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.verified_user_rounded, color: Colors.green, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Alex Johnson",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black87),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 16),
                      SizedBox(width: 4),
                      Text("4.85 Rating", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFFB8C00))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text("+91 98765 43210", style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
             onPressed: () {},
             icon: const Icon(Icons.edit_note_rounded, color: Colors.black54),
          )
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            context,
            "152", "Total Rides", 
            Icons.directions_car_filled_rounded, 
            Colors.blueAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ActivityScreen())),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _statCard(
            context,
            "₹2.4k", "Saved", 
            Icons.savings_rounded, 
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _statCard(BuildContext context, String value, String label, IconData icon, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5)),
          ],
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2),
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _menuItem(
    BuildContext context, 
    {required IconData icon, 
    required String title, 
    required String subtitle, 
    required Color color, 
    VoidCallback? onTap}
  ) {
    return InkWell(
      onTap: onTap ?? () {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$title feature coming soon!")));
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.black87)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {
          // Show confirmation
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Log Out?"),
              content: const Text("Are you sure you want to log out of your account?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx), 
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx); // Close dialog
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  }, 
                  child: const Text("Log Out", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          backgroundColor: const Color(0xFFFFEBEE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
