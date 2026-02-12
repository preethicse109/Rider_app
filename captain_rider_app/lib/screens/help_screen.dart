
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'terms_conditions_screen.dart';
import 'privacy_policy_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Help & Support', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildLink(context, 'Terms & Conditions', const TermsConditionsScreen()),
            _buildLink(context, 'Privacy Policy', const PrivacyPolicyScreen()),
            _buildLink(context, 'Contact Us', null),
            _buildLink(context, 'FAQ', null),
          ],
        ),
      ),
    );
  }

  Widget _buildLink(BuildContext context, String title, Widget? targetScreen) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
         if (targetScreen != null) {
           Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
         } else {
           // Implement fallback or webview for contact/faq
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Coming Soon")));
         }
      },
    );
  }
}
