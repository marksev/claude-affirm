import 'package:flutter/material.dart';

class AffirmationCategory {
  final String id;
  final String name;
  final IconData icon;
  final List<Color> gradientColors;
  final List<String> affirmations;

  const AffirmationCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.gradientColors,
    required this.affirmations,
  });
}
