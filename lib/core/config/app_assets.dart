/// Centralized brand asset paths.
abstract final class AppAssets {
  static const String appIcon = 'assets/branding/echo-app-icon.png';
  static const String wordmark = 'assets/branding/echo-wordmark-logo.png';
  static const String splashArt = 'assets/branding/echo-splash-art.png';
  static const String mascotSource = 'assets/branding/mascot-source.png';

  // Onboarding — one unique illustration per step
  static const String onboardingFeed = 'assets/illustrations/echo-onboarding-feed.png';
  static const String onboardingCapture = 'assets/illustrations/echo-onboarding-capture.png';
  static const String onboardingMemories = 'assets/illustrations/echo-onboarding-memories.png';
  static const String onboardingHero = 'assets/illustrations/echo-onboarding-hero-01.png';

  static const List<String> onboardingSlides = [
    onboardingFeed,
    onboardingCapture,
    onboardingMemories,
  ];
}
