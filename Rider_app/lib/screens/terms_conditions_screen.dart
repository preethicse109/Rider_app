
import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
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
              "User Agreement",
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
                "By downloading or using our platform, you agree to be bound by these Terms and Conditions. This agreement governs the relationship between you (the User) and our transportation network platform."),

            _sectionTitle("2. Role as Intermediary"),
            _sectionText(
                "Our app acts as a digital technology platform. We connect you with independent 'Captains' (drivers). Please note:"),
            _bulletPoint("The service contract is between you and the Captain directly."),
            _bulletPoint("We are not responsible for the quality of the vehicle or the behavior of the Captain."),
            _bulletPoint("We facilitate matching and payment processing only."),

            _sectionTitle("3. User Eligibility"),
            _bulletPoint("You must be at least 18 years old to create an account."),
            _bulletPoint("You agree to provide accurate and truthful profile information."),
            _bulletPoint("You are responsible for maintaining the confidentiality of your login credentials."),

            _sectionTitle("4. Payment & Fares"),
            _bulletPoint("Fares are calculated based on base fees, distance, and duration."),
            _bulletPoint("Taxes and tolls (if applicable) are added to the final fare."),
            _bulletPoint("Payments are generally non-refundable once the trip is completed."),
            _bulletPoint("We reserve the right to revise fares at any time based on demand or market conditions."),

            _sectionTitle("5. Prohibited Conduct"),
            _bulletPoint("Do not use the service for illegal transportation or parcel delivery."),
            _bulletPoint("Do not cause nuisance or damage to the Captain's vehicle."),
            _bulletPoint("Do not engage in harassment or abusive behavior toward service providers."),

            _sectionTitle("6. Delivery Services"),
            _sectionText(
                "For parcel delivery, users are prohibited from sending:"),
            _bulletPoint("Hazardous or inflammable materials."),
            _bulletPoint("Illegal substances or high-value items (Jewelry, large cash sums)."),
            _bulletPoint("Perishables unsuitable for bike/auto transport."),

            _sectionTitle("7. Limitation of Liability"),
            _sectionText(
                "We shall not be liable for any indirect, incidental, or consequential damages arising from the use of our services, including loss of property or personal injury during trips initiated via the platform."),

            _sectionTitle("8. Modifications"),
            _sectionText(
                "We reserve the right to modify these terms at any time. Continued use of the app following updates constitutes acceptance of the new terms."),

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
            decoration: const BoxDecoration(color: Colors.blueGrey, shape: BoxShape.circle),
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
