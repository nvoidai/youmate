/// Runtime configuration is passed with --dart-define. Never commit API keys.
class AppConfig {
  AppConfig._();

  static const googlePlacesApiKey = String.fromEnvironment(
    'AIzaSyAHz_C-1ltDxKIW3AUcV9iajv-A3z9DSZE',//
  );

  static const googleRoutesApiKey = String.fromEnvironment(
    'GOOGLE_ROUTES_API_KEY',
  );

  /// Set true only after configuring the native Maps SDK key in Android/iOS.
  static const mapsSdkConfigured = bool.fromEnvironment(
    'AIzaSyAHz_C-1ltDxKIW3AUcV9iajv-A3z9DSZE',
    defaultValue: false,
  );

  static bool get placesConfigured => googlePlacesApiKey.isNotEmpty;
}

