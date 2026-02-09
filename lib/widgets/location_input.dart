import 'package:flutter/material.dart';

class LocationInput extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool isFrom;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;

  const LocationInput({
    super.key,
    required this.icon,
    required this.hint,
    required this.isFrom,
    this.onSubmitted,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: isFrom ? Colors.blueGrey : Colors.amber),
        const SizedBox(width: 15),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.normal),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onSubmitted: onSubmitted,
          ),
        ),
      ],
    );
  }
}
