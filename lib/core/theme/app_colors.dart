import 'package:flutter/material.dart';

class AppColors {
  // Brand colors
  static const Color primary = Color(0xFF00C853); // Vibrant inDrive green
  static const Color primaryDark = Color(0xFF009624);
  static const Color primaryLight = Color(0xFF5EFC82);
  static const Color primaryMuted = Color(0xFFE8F5E9);

  // Accent & Secondary
  static const Color secondary = Color(0xFF1E293B); // Slate 800
  static const Color secondaryLight = Color(0xFF334155);

  // Background & Surfaces
  static const Color background = Color(0xFFF8FAFC); // Slate 50
  static const Color surface = Colors.white;
  static const Color surfaceElevated = Colors.white;
  static const Color card = Colors.white;

  // Dark Theme Surfaces
  static const Color backgroundDark = Color(0xFF0F172A); // Slate 900
  static const Color surfaceDark = Color(0xFF1E293B); // Slate 800
  static const Color cardDark = Color(0xFF1E293B);

  // Text colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textInverse = Colors.white;

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Functional colors
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color disabled = Color(0xFFCBD5E1);

  // Ride-specific
  static const Color pickupPin = Color(0xFF10B981); // Green
  static const Color destinationPin = Color(0xFFEF4444); // Red
  static const Color driverPin = Color(0xFF3B82F6); // Blue
  static const Color routePolyline = Color(0xFF0F172A); // Dark Slate
}
