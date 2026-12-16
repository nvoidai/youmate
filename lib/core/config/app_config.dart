/// Runtime configuration is supplied at build/run time. Never commit API keys.
class AppConfig {
  AppConfig._();

  /// Places API (New) REST key supplied with --dart-define.
  static const googlePlacesApiKey = String.fromEnvironment(
    'GOOGLE_PLACES_API_KEY',
  );

  /// Enables the in-app map UI only after the native Android Maps SDK key
  /// has been added to android/local.properties.
  static const mapsSdkConfigured = bool.fromEnvironment(
    'GOOGLE_MAPS_SDK_CONFIGURED',
    defaultValue: false,
  );

  static bool get placesConfigured => googlePlacesApiKey.isNotEmpty;
}
