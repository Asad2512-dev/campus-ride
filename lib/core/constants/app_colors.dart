import 'package:flutter/material.dart';

/// CampusRide design tokens — color palette.
/// All color values are centralized here. Never use raw hex in widgets.
abstract final class AppColors {
  // Brand
  static const Color forestGreen = Color(0xFF15352C);
  static const Color primaryGreen = Color(0xFF2F7D5B);
  static const Color softMint = Color(0xFFE8F3EC);

  // Backgrounds
  static const Color background = Color(0xFFF6F8F6);
  static const Color surface = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF202923);
  static const Color textSecondary = Color(0xFF68736B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders & dividers
  static const Color border = Color(0xFFE1E7E2);
  static const Color divider = Color(0xFFE1E7E2);

  // Semantic
  static const Color error = Color(0xFFC33D3D);
  static const Color errorLight = Color(0xFFFBEDED);
  static const Color warning = Color(0xFFA96612);
  static const Color warningLight = Color(0xFFFFF4E6);
  static const Color success = Color(0xFF2F7D5B);
  static const Color successLight = Color(0xFFE8F3EC);

  // Interactive
  static const Color primaryHover = Color(0xFF256A4C);
  static const Color focusRing = Color(0x332F7D5B);
  static const Color ripple = Color(0x1A2F7D5B);
  static const Color disabled = Color(0xFFB8C0BA);
  static const Color disabledBackground = Color(0xFFF0F2F0);

  // Map canvas & preview
  static const Color mapBackground = Color(0xFFEBF1ED);
  static const Color mapBuilding = Color(0xFFDFE7E1);
  static const Color mapPlaceholder = Color(0xFFE8ECEF);
  static const Color mapCanvas = Color(0xFFF0F4F1);
}
