/// Runtime configuration is passed with --dart-define. Never commit API keys.
class AppConfig {
  AppConfig._();

  static const googlePlacesApiKey = String.fromEnvironment(
    'GOOGLE_PLACES_API_KEY',
  );

  static const googleRoutesApiKey = String.fromEnvironment(
    'GOOGLE_ROUTES_API_KEY',
  );

  /// Set true only after configuring the native Maps SDK key in Android/iOS.
  static const mapsSdkConfigured = bool.fromEnvironment(
    'GOOGLE_MAPS_SDK_CONFIGURED',
    defaultValue: false,
  );

  static bool get placesConfigured => googlePlacesApiKey.isNotEmpty;
}
