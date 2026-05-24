import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const primary = Color(0xFF9B86BD);
  static const primaryLight = Color(0xFFC8B8DB);
  static const primaryDark = Color(0xFF7A5FA3);

  // Timer Colors
  static const timerPrimary = Color(0xFFB794D6);
  static const timerAccent = Color(0xFFD4A5D9);

  // Light Mode (Instagram style)
  static const lightBackground = Color(0xFFFFFFFF); // Pure white
  static const lightSurface = Color(0xFFF7F6FB); // Light gray for boxes
  static const lightText = Color(0xFF1A1A1A);
  static const lightTextSecondary = Color(0xFF666666);

  // Dark Mode (Instagram style)
  static const darkBackground = Color(0xFF000000); // Pure black
  static const darkSurface = Color(0xFF1A1A1A); // Dark gray for boxes
  static const darkText = Color(0xFFFFFFFF);
  static const darkTextSecondary = Color(0xFFB0B0B0);

  // Class Colors (6 predefined colors)
  static const List<Color> classColors = [
    Color(0xFF6B9BD1), // Blue
    Color(0xFF7BC47F), // Green
    Color(0xFFF4A261), // Orange
    Color(0xFFE76F9F), // Pink
    Color(0xFF9B86BD), // Purple
    Color(0xFFFFB84D), // Yellow
  ];

  // Tint Colors (5 predefined colors)
  static const List<Color> tintColors = [
    Color(0xFFA8C5DD), // Blue
    Color(0xFFB8D8BA), // Green
    Color(0xFFF4C4A0), // Orange
    Color(0xFFF5B7C8), // Pink
    Color(0xFFC8B8DB), // Purple
  ];

  // Utility Colors
  static const error = Color(0xFFE53935);
  static const success = Color(0xFF43A047);
  static const warning = Color(0xFFFB8C00);
}