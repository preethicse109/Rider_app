
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Terms & Conditions", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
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
              "Captain Service Agreement",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(
              "Effective Date: February 2026",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 30),
            
            _sectionTitle("1. Acceptance of Terms"),
            _sectionText(
                "By registering as a Captain on our platform, you agree to be bound by these Terms and Conditions. You acknowledge that you are an independent contractor and not an employee of the platform."),

            _sectionTitle("2. Service Standard"),
            _sectionText(
                "As a Captain, you represent and warrant that:"),
            _bulletPoint("You possess a valid commercial driving license and all required permits."),
            _bulletPoint("Your vehicle is maintained in a safe, clean, and roadworthy condition."),
            _bulletPoint("You will provide services in a professional, courteous, and safe manner."),

            _sectionTitle("3. Safety and Security"),
            _bulletPoint("You agree to follow all local traffic laws and regulations."),
            _bulletPoint("You will not use the app while driving for non-essential purposes."),
            _bulletPoint("You will report any accidents or incidents promptly via the app support."),

            _sectionTitle("4. Payments & Commission"),
            _bulletPoint("The platform collects fares on your behalf for digital transactions."),
            _bulletPoint("A service fee (commission) is deducted from the gross fare as specified in your dashboard."),
            _bulletPoint("Earnings are settled to your linked bank account according to the platform's payment cycle."),

            _sectionTitle("5. Account Suspension"),
            _sectionText(
                "We reserve the right to suspend or terminate your account for:"),
            _bulletPoint("Violation of traffic laws or safety protocols."),
            _bulletPoint("Consistently low ratings from riders."),
            _bulletPoint("Fraudulent activities or misuse of the platform."),

            _sectionTitle("6. Limitation of Liability"),
            _sectionText(
                "The platform is not responsible for any damage to your vehicle, personal injury, or third-party liabilities arising during the course of your service. You are required to maintain valid vehicle insurance."),

            _sectionTitle("7. Modifications"),
            _sectionText(
                "Terms may be updated periodically. Your continued use of the platform constitutes agreement to the updated terms."),

            const SizedBox(height: 50),
            Center(
              child: Text(
                "By using this app, you acknowledge that you have read and understood these terms.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], fontSize: 12, fontStyle: FontStyle.italic),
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
            margin: const EdgeInsets.only(top: 8),
            height: 5,
            width: 5,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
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
