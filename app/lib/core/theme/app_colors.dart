import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryContainer = Color(0xFFEDE9FF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF3D35B8);

  static const Color secondary = Color(0xFF00BCD4);
  static const Color secondaryContainer = Color(0xFFB2EBF2);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Finance semantics
  static const Color positive = Color(0xFF2E7D32);
  static const Color positiveContainer = Color(0xFFE8F5E9);
  static const Color negative = Color(0xFFC62828);
  static const Color negativeContainer = Color(0xFFFFEBEE);
  static const Color settled = Color(0xFF757575);
  static const Color pending = Color(0xFFF57F17);

  // Surfaces
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color background = Color(0xFFF8F8FC);
  static const Color outline = Color(0xFFE0E0E0);

  // Text
  static const Color onSurface = Color(0xFF212121);
  static const Color onSurfaceVariant = Color(0xFF757575);

  // Dark mode
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkSurfaceVariant = Color(0xFF2C2C2C);
  static const Color darkOnSurface = Color(0xFFE0E0E0);
  static const Color darkPrimary = Color(0xFF9D97FF);
  static const Color darkPositive = Color(0xFF66BB6A);
  static const Color darkNegative = Color(0xFFEF9A9A);

  // Category colours
  static const Map<String, Color> categoryColors = {
    'food': Color(0xFFFF7043),
    'travel': Color(0xFF1976D2),
    'rent': Color(0xFF7B1FA2),
    'utilities': Color(0xFFF57C00),
    'entertainment': Color(0xFFE91E63),
    'groceries': Color(0xFF388E3C),
    'healthcare': Color(0xFFD32F2F),
    'shopping': Color(0xFFF06292),
    'subscriptions': Color(0xFF00897B),
    'other': Color(0xFF757575),
  };

  // Group cover colours (12 presets from design system)
  static const List<Color> groupCoverColors = [
    Color(0xFF6C63FF),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
    Color(0xFFF4511E),
    Color(0xFFFFB300),
    Color(0xFF6D4C41),
    Color(0xFF546E7A),
    Color(0xFFEC407A),
  ];

  // Branded shadow
  static const Color brandShadow = Color(0x1F6C63FF);
}
