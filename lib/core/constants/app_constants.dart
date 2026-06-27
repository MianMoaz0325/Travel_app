/// Single source of truth for "magic numbers" used across the UI.
/// Tweak animation feel or spacing rhythm for the whole app from here.
class AppDurations {
  AppDurations._();

  static const splashMinDisplay = Duration(milliseconds: 1800);
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 600);
  static const pageTransition = Duration(milliseconds: 400);
}

class AppRadii {
  AppRadii._();

  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double pill = 100;
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Centralized asset paths. Drop real exported images/lottie files into
/// `assets/images` and `assets/lottie`, register them in pubspec.yaml,
/// then reference them only through this class.
class AppAssets {
  AppAssets._();

  static const logo = 'assets/images/logo.png';
  static const onboardingIllustration = 'assets/images/onboarding.png';
  static const successCheck = 'assets/lottie/success_check.json';

  // Placeholder remote images used by mock repositories until real CMS /
  // backend image URLs are wired up.
  static const sampleDestination1 =
      'https://images.unsplash.com/photo-1573790387438-4da905039392?w=800';
  static const sampleDestination2 =
      'https://images.unsplash.com/photo-1601581875309-fafbf2d3ed3a?w=800';
  static const sampleDestination3 =
      'https://images.unsplash.com/photo-1518548419970-9c6c9b2a9c1f?w=800';
}
