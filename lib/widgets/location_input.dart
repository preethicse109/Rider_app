import 'package:flutter/material.dart';

class LocationInput extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool isFrom;
  final ValueChanged<String>? onSubmitted;

  const LocationInput({
    super.key,
    required this.icon,
    required this.hint,
    required this.isFrom,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: isFrom ? Colors.green : Colors.red),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: hint,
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
