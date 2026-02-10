
import 'package:flutter/material.dart';

class RideOptionCard extends StatelessWidget {
  final String type;
  final String etaOrRating;
  final String price;
  final IconData icon;

  const RideOptionCard({
    super.key,
    required this.type,
    required this.etaOrRating,
    required this.price,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.amber[100],
          child: Icon(icon, color: Colors.black),
        ),
        title: Text(type),
        subtitle: Text(etaOrRating),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              price,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
