import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Modern Green Palette
  static const Color primary = Color(0xFF00C853); // Vibrant Green
  static const Color primaryDark = Color(0xFF00A842);
  static const Color primaryLight = Color(0xFF5EFC82);
  static const Color primarySoft = Color(0xFFE8F5E9);
  
  // Accent Colors - Complementary Palette
  static const Color accent = Color(0xFF00B8D4); // Cyan
  static const Color accentOrange = Color(0xFFFF6E40);
  static const Color accentPurple = Color(0xFF7C4DFF);
  static const Color accentPink = Color(0xFFFF4081);
  static const Color accentYellow = Color(0xFFFFD600);
  
  // Background Colors - Clean & Modern
  static const Color background = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0A1929);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFAFBFC);
  
  // Text Colors - High Contrast
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF718096);
  static const Color textTertiary = Color(0xFFA0AEC0);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textDisabled = Color(0xFFCBD5E0);
  
  // Status Colors - Clear Indicators
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFB300);
  static const Color error = Color(0xFFFF3D00);
  static const Color info = Color(0xFF00B8D4);
  
  // Neutral Colors
  static const Color gray50 = Color(0xFFF7FAFC);
  static const Color gray100 = Color(0xFFEDF2F7);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray300 = Color(0xFFCBD5E0);
  static const Color gray400 = Color(0xFFA0AEC0);
  static const Color gray500 = Color(0xFF718096);
  static const Color gray600 = Color(0xFF4A5568);
  static const Color gray700 = Color(0xFF2D3748);
  static const Color gray800 = Color(0xFF1A202C);
  static const Color gray900 = Color(0xFF171923);
  
  // Modern Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF00B8D4), Color(0xFF0097A7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF7C4DFF), Color(0xFF651FFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF6E40), Color(0xFFFF3D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A202C), Color(0xFF2D3748)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Glass Effect
  static const Color glassBackground = Color(0x40FFFFFF);
  static const Color glassBorder = Color(0x30FFFFFF);
  
  // Shadows
  static const Color shadowLight = Color(0x0A000000);
  static const Color shadowMedium = Color(0x14000000);
  static const Color shadowDark = Color(0x1F000000);
  
  // Overlay
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
  
  // Divider
  static const Color divider = Color(0xFFE2E8F0);
  
  // --- YEH ADD KARNA ZAROORI HAI (Missing Colors) ---
  
  // 1. Aapke errors ke liye missing colors
  static const Color primaryGreen = Color(0xFF00C853); // Same as primary
  static const Color backgroundLight = Color(0xFFF5F7FA); // Same as background
  static const Color backgroundWhite = Color(0xFFFFFFFF); // Same as surface
  static const Color backgroundCard = Color(0xFFFFFFFF); // Same as surface
  
  // 2. Gray colors jo errors mein missing hain
  static const Color grayLight = Color(0xFFE2E8F0); // Same as gray200
  static const Color grayMedium = Color(0xFF718096); // Same as gray500
  
  // 3. Status colors jo errors mein missing hain
  static const Color danger = Color(0xFFFF3D00); // Same as error
  static const Color accentBlue = Color(0xFF00B8D4); // Same as accent
  
  // 4. Alternative names for compatibility
  static const Color green = Color(0xFF00C853);
  static const Color blue = Color(0xFF00B8D4);
  static const Color red = Color(0xFFFF3D00);
  static const Color orange = Color(0xFFFF6E40);
  static const Color purple = Color(0xFF7C4DFF);
  static const Color pink = Color(0xFFFF4081);
  static const Color yellow = Color(0xFFFFD600);
}