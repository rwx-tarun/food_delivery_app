import 'package:flutter/material.dart';

/// Centralized color palette for the app.
/// Tweak these and the whole theme follows.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFF6B35); // warm coral-orange
  static const Color primaryDark = Color(0xFFE85423);
  static const Color secondary = Color(0xFF2EC4B6); // teal accent

  // Neutrals
  static const Color ink = Color(0xFF1A1A2E); // near-black text
  static const Color slate = Color(0xFF6B7280); // muted text
  static const Color cloud = Color(0xFFF4F5F7); // light surface
  static const Color line = Color(0xFFE6E8EC); // borders

  // Feedback
  static const Color success = Color(0xFF22C55E);
  static const Color star = Color(0xFFFFB800);
  static const Color error = Color(0xFFEF4444);

  static const Color white = Color(0xFFFFFFFF);
}
