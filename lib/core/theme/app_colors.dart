import 'package:flutter/material.dart';

/// Application color palette.
/// Modern dark theme with Red, Black, White accents.
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFFE53935);        // Vibrant red
  static const Color primaryLight = Color(0xFFFF6F60);   // Lighter red
  static const Color primaryDark = Color(0xFFAB000D);    // Darker red

  // Background colors
  static const Color background = Color(0xFF0D0D0D);     // Near black
  static const Color surface = Color(0xFF1A1A1A);        // Slightly lighter
  static const Color cardBackground = Color(0xFF1E1E1E); // Card surfaces
  static const Color bottomNav = Color(0xFF0F0F0F);      // Bottom nav bar
  static const Color playerBackground = Color(0xFF121212);

  // Text colors
  static const Color textPrimary = Color(0xFFFAFAFA);    // Almost white
  static const Color textSecondary = Color(0xFFB3B3B3);  // Muted white
  static const Color textMuted = Color(0xFF6B6B6B);      // Very muted

  // Accent / Utility
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF50);
  static const Color shimmerBase = Color(0xFF1E1E1E);
  static const Color shimmerHighlight = Color(0xFF2A2A2A);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient playerGradient(Color dominantColor) {
    return LinearGradient(
      colors: [
        dominantColor.withValues(alpha: 0.6),
        background,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.0, 0.7],
    );
  }
}
