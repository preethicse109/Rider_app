
import 'package:flutter/material.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Safety Toolkit"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               // 1. SOS Emergency Section
              _buildSOSSection(),

              const SizedBox(height: 40),

              // 2. Safety Features
              const Text("SAFETY FEATURES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
              const SizedBox(height: 20),
              _safetyFeatureItem(
                Icons.share_location_rounded, 
                "Share Trip Status", 
                "Let friends and family track your live journey.",
                Colors.blue,
              ),
              _safetyFeatureItem(
                Icons.verified_user_rounded, 
                "Ride Insurance", 
                "You are covered by our premium accidental insurance.",
                Colors.green,
              ),
              _safetyFeatureItem(
                Icons.phone_in_talk_rounded, 
                "Contact Anonymization", 
                "Your number is never shared with drivers.",
                Colors.purple,
              ),
              _safetyFeatureItem(
                Icons.security_rounded, 
                "Safety Training", 
                "How to stay safe during your commute.",
                Colors.orange,
              ),

              const SizedBox(height: 40),

              // 3. Trusted Contacts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("TRUSTED CONTACTS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
                  TextButton(onPressed: () {}, child: const Text("+ Add", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 10),
              _contactItem("Mom", "+91 98765 43210"),
              _contactItem("Deepak (Brother)", "+91 87654 32109"),
              
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSOSSection() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 5))],
            ),
            child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 20),
          const Text(
            "Emergency SOS",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black),
          ),
          const SizedBox(height: 10),
          const Text(
            "Immediately notify emergency services and your trusted contacts about your situation.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, height: 1.5, fontSize: 14),
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: const Text("ACTIVATE SOS", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _safetyFeatureItem(IconData icon, String title, String sub, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 5),
                Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactItem(String name, String phone) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 18, backgroundColor: Colors.blueGrey, child: Icon(Icons.person, color: Colors.white, size: 18)),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(phone, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          const Icon(Icons.call_rounded, color: Colors.green, size: 20),
        ],
      ),
    );
  }
}
