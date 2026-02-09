
import 'package:flutter/material.dart';
import 'package:rider_app/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.amber[400],
        elevation: 0,
        title: const Text('My Profile', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section with User Info
            Container(
              color: Colors.amber[400],
              padding: const EdgeInsets.only(bottom: 30, left: 20, right: 20),
              child: const Row(
                children: [
                   CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                   SizedBox(width: 20),
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "User Name",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "+91 98765 43210",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // Menu Items
            _buildProfileItem(context, icon: Icons.history, title: 'My Rides', onTap: () {}),
            _buildProfileItem(context, icon: Icons.payment, title: 'Payments', onTap: () {}),
            _buildProfileItem(context, icon: Icons.favorite_border, title: 'My Favorites', onTap: () {}),
            _buildProfileItem(context, icon: Icons.card_giftcard, title: 'Refer and Earn', onTap: () {}),
            _buildProfileItem(context, icon: Icons.local_offer_outlined, title: 'Promotions', onTap: () {}),
            const Divider(),
            _buildProfileItem(context, icon: Icons.support_agent, title: 'Support', onTap: () {}),
            _buildProfileItem(context, icon: Icons.info_outline, title: 'About', onTap: () {}),
            
            // Logout
            _buildProfileItem(
              context, 
              icon: Icons.logout, 
              title: 'Logout', 
              textColor: Colors.red,
              iconColor: Colors.red,
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.black87),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? Colors.black87,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
