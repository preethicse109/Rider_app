
import 'package:flutter/material.dart';
import 'package:rider_app/screens/login_screen.dart';
import 'package:rider_app/screens/wallet_screen.dart';
import 'package:rider_app/screens/privacy_policy_screen.dart';
import 'package:rider_app/screens/terms_conditions_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Account"),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 1. Profile Header
            _buildProfileCard(),

            const SizedBox(height: 10),

            // 2. Stats Section
            _buildStatsRow(),

            const SizedBox(height: 20),

            // 3. Menu Sections
            _buildMenuSection("Preferences", [
              _profileItem(Icons.favorite_outline_rounded, "Saved Places", "Home, Work & more"),
              _profileItem(Icons.notifications_none_rounded, "Notifications", "Settings & alerts"),
            ]),

            _buildMenuSection("Payments", [
              _profileItem(Icons.wallet_outlined, "Payment Methods", "Cards, UPI, Cash", onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletScreen()));
              }),
              _profileItem(Icons.card_giftcard_rounded, "Promos & Gift Cards", "4 active offers"),
            ]),

            _buildMenuSection("Support", [
              _profileItem(Icons.help_outline_rounded, "Help Center", "FAQs & live support"),
              _profileItem(Icons.privacy_tip_outlined, "Privacy Policy", "How we handle your data", onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()));
              }),
              _profileItem(Icons.description_outlined, "Terms & Conditions", "Usage and legal terms", onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsConditionsScreen()));
              }),
            ]),

            // 4. Logout
            _buildLogoutButton(context),

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      margin: const EdgeInsets.all(25),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFB300), width: 2),
            ),
            child: const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFF8F9FA),
              child: Icon(Icons.person, size: 45, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Rider",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: -0.5),
                ),
                SizedBox(height: 5),
                Text(
                  "Phone number",
                  style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.stars_rounded, color: Color(0xFFFFB300), size: 16),
                    SizedBox(width: 5),
                    Text(
                      "Gold Member",
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFFFFB300)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined, color: Colors.grey, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _statBox("4.8 ★", "Rating"),
          _statBox("152", "Rides"),
          _statBox("3.2k", "Points"),
        ],
      ),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 35, top: 15, bottom: 15),
          child: Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _profileItem(IconData icon, String title, String sub, {VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(15)),
        child: Icon(icon, color: Colors.black87, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      subtitle: Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      onTap: onTap ?? () {},
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(35.0),
      child: TextButton.icon(
        onPressed: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        },
        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
        label: const Text(
          "LOG OUT",
          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, letterSpacing: 1.0),
        ),
      ),
    );
  }
}
