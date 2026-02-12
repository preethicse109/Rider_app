
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Privacy Policy", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Privacy Policy for Captains",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(
              "Last Updated: February 2026",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 30),
            _sectionTitle("1. Data Collection"),
            _sectionText(
                "We collect personal and professional information necessary to provide and secure our services."),
            _bulletPoint("Identity: Name, email, phone, and government IDs (DL, RC)."),
            _bulletPoint("Location: To match you with riders and track trips, we collect background location data when you are online."),
            _bulletPoint("Vehicle Info: Make, model, and registration details."),
            
            _sectionTitle("2. Background Location Usage"),
            _sectionText(
                "When you switch your status to 'Online', this app collects location data to enable nearby ride matching and trip progress tracking, even when the app is closed or not in use. This data is essential for the service and is shared with the rider during the trip."),

            _sectionTitle("3. Information Sharing"),
            _bulletPoint("Riders: See your name, rating, vehicle details, and real-time location when a trip is active."),
            _bulletPoint("Banking: Shared with payment processors to settle your earnings."),
            _bulletPoint("Safety: Location may be shared with emergency services if an SOS is triggered."),

            _sectionTitle("4. Data Security"),
            _sectionText(
                "We use military-grade encryption to protect your professional sensitive data (ID documents, bank details). Access is restricted to authorized personnel only."),

            _sectionTitle("5. Your Rights"),
            _bulletPoint("You can update your personal information in the profile section."),
            _bulletPoint("You can request account deletion, which will remove your document copies and sensitive data, subject to legal retention requirements."),

            _sectionTitle("6. Contact Support"),
            _sectionText(
                "For privacy-related concerns, please message us through the support section or email captain-support@commuteapp.com."),
            
            const SizedBox(height: 50),
            Center(
              child: Text(
                "© 2026 Captain App Platform. All rights reserved.",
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
