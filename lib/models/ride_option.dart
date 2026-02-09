
import 'package:flutter/material.dart';

class RideOption {
  final String type;
  final String etaOrRating;
  final String price;
  final IconData icon;

  const RideOption({
    required this.type,
    required this.etaOrRating,
    required this.price,
    required this.icon,
  });
}
