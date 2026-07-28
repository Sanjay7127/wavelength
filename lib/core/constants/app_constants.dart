/// App-wide constants that aren't configuration (see [AppConstants] for
/// values a user might reasonably want to tweak via settings).
class AppConstants {
  AppConstants._();

  static const String appName = 'Wavelength';
  static const String appTagline = 'Your music, your device, your rules.';

  /// GitHub project URL shown on the About screen.
  static const String repositoryUrl =
      'https://github.com/Sanjay7127/SpotiFLAC-Mobile';

  static const int recentlyPlayedLimit = 100;
  static const Duration defaultSeekStep = Duration(seconds: 10);

  // Spacing scale used across the app for consistent rhythm.
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;

  static const double cornerRadiusSm = 12;
  static const double cornerRadiusMd = 16;
  static const double cornerRadiusLg = 24;

  static const Duration transitionDuration = Duration(milliseconds: 280);
}
