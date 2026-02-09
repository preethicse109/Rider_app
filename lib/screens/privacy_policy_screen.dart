
import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Privacy Policy for App",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(
              "Last Updated: February 2026",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 30),
            _sectionTitle("1. Introduction"),
            _sectionText(
                "Welcome to our professional commute platform. We value your privacy and are committed to protecting your personal data. This policy explains how we collect, use, and safeguard your information when you use our services."),
            
            _sectionTitle("2. Information We Collect"),
            _bulletPoint("Personal Info: Name, email, phone number, and profile picture."),
            _bulletPoint("Location Data: Real-time GPS coordinates for trip tracking and matching with nearby riders."),
            _bulletPoint("Transaction Data: Payment details, ride history, and billing information."),
            _bulletPoint("Device Info: IP address, device type, OS version, and app usage logs."),

            _sectionTitle("3. How We Use Your Data"),
            _bulletPoint("To facilitate ride bookings and real-time tracking."),
            _bulletPoint("To process secure payments via encrypted gateways."),
            _bulletPoint("To improve app performance and user experience."),
            _bulletPoint("To send service updates, security alerts, and support messages."),
            _bulletPoint("To prevent fraud and ensure safety during travels."),

            _sectionTitle("4. Information Sharing"),
            _sectionText(
                "We do not sell your data. We share information only with:"),
            _bulletPoint("Drivers/Riders: Necessary trip details like name and pickup location."),
            _bulletPoint("Payment Processors: Securely handling transactions."),
            _bulletPoint("Legal Authorities: When required by law or to protect user safety."),

            _sectionTitle("5. Data Security"),
            _sectionText(
                "We implement industry-standard AES encryption for data in transit and at rest. While we strive for absolute security, no method of transmission is 100% secure."),

            _sectionTitle("6. Your Rights"),
            _bulletPoint("Access: View your personal data stored with us."),
            _bulletPoint("Correction: Update incorrect profile information."),
            _bulletPoint("Deletion: Request account and data removal at any time."),
            _bulletPoint("Opt-out: Manage non-essential notifications in settings."),

            _sectionTitle("7. Contact Us"),
            _sectionText(
                "If you have questions about this policy, please reach out to our privacy team at privacy@commuteapp.com."),
            
            const SizedBox(height: 50),
            Center(
              child: Text(
                "© 2026 Commute App Platform. All rights reserved.",
                style: TextStyle(color: Colors.grey[400], fontSize: 11),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.black),
      ),
    );
  }

  Widget _sectionText(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.6),
    );
  }

  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            height: 6,
            width: 6,
            decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
