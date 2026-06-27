import 'package:flutter/material.dart';

/// Centralized color palette for Voyago.
///
/// Every color used anywhere in the app should come from here — never
/// hardcode a hex value inside a widget. This keeps re-theming (dark mode,
/// seasonal palettes, white-labeling) to a single-file change.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------
  static const Color primaryNavy = Color(0xFF142850);
  static const Color primaryNavyDark = Color(0xFF0B1B33);
  static const Color primaryBlue = Color(0xFF2F6FED);
  static const Color primaryBlueLight = Color(0xFF5C92F2);
  static const Color accentSky = Color(0xFF7FB8FF);

  // ---------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryNavyDark, primaryNavy],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryBlue, primaryBlueLight],
  );

  static const LinearGradient cardOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC0B1B33)],
  );

  // ---------------------------------------------------------------------
  // Surfaces
  // ---------------------------------------------------------------------
  static const Color background = Color(0xFFF6F8FC);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFEFF2F8);
  static const Color divider = Color(0xFFE3E7EF);

  // ---------------------------------------------------------------------
  // Text
  // ---------------------------------------------------------------------
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF667085);
  static const Color textMuted = Color(0xFF98A2B3);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFB7C2DA);

  // ---------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------
  static const Color success = Color(0xFF1FAD66);
  static const Color successLight = Color(0xFFE3F8ED);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE5484D);
  static const Color errorLight = Color(0xFFFCE9E9);

  // ---------------------------------------------------------------------
  // Misc / ratings / chips
  // ---------------------------------------------------------------------
  static const Color star = Color(0xFFFFB020);
  static const Color chipBackground = Color(0xFFEFF2F8);
  static const Color chipSelectedBackground = primaryBlue;

  // Shadows
  static BoxShadow softShadow({Color color = primaryNavy, double opacity = 0.08}) {
    return BoxShadow(
      color: color.withOpacity(opacity),
      blurRadius: 24,
      offset: const Offset(0, 10),
    );
  }
}
