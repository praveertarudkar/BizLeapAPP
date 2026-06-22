import 'package:flutter/material.dart';

class AppColors {
  // Brand color from the logo: Bright Lime/Yellow
  static const Color primary = Color(0xFFD9E021); 
  static const Color accent = Color(0xFFE4FF1A);
  
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color background = Color(0xFF000000); // Pure black as per logo bg
  static const Color surface = Color(0xFF111111);
  static const Color glass = Color(0x14FFFFFF); 
  
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textDim = Colors.white54;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFFAAB41A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [
      Color(0x1AFFFFFF),
      Color(0x05FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
