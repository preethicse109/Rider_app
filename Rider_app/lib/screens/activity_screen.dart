
import 'package:flutter/material.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Your Activity"),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.black.withOpacity(0.05), height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        physics: const BouncingScrollPhysics(),
        children: [
          _buildActivityGroup("Today", [
            _activityTile(
              "Express Bike Ride",
              "Completed • 10:30 AM",
              "₹45.00",
              Icons.motorcycle_rounded,
              Colors.blue,
            ),
          ]),
          const SizedBox(height: 30),
          _buildActivityGroup("Yesterday", [
            _activityTile(
              "Evening Auto Ride",
              "Completed • 06:15 PM",
              "₹85.00",
              Icons.electric_rickshaw_rounded,
              Colors.green,
            ),
            _activityTile(
              "Parcel Delivery",
              "Delivered • 02:45 PM",
              "₹120.00",
              Icons.delivery_dining_rounded,
              Colors.purple,
            ),
          ]),
          const SizedBox(height: 30),
          _buildActivityGroup("Oct 20", [
            _activityTile(
              "Luxury Cab Ride",
              "Completed • 08:00 AM",
              "₹250.00",
              Icons.local_taxi_rounded,
              Colors.orange,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildActivityGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 5, bottom: 15),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black54),
          ),
        ),
        ...items,
      ],
    );
  }

  Widget _activityTile(String title, String state, String price, IconData icon, Color accent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: Colors.black.withOpacity(0.01)),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.1), // Fixed opacity color
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black),
                ),
                const SizedBox(height: 4),
                Text(
                  state,
                  style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 4),
              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
            ],
          ),
        ],
      ),
    );
  }
}
