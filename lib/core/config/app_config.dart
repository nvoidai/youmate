/// Runtime configuration is supplied at build/run time. Never commit API keys.
class AppConfig {
  AppConfig._();

  /// API gateway host. Override the individual service URLs when services are
  /// deployed on separate hosts instead of gateway path prefixes.
  static const apiGatewayBaseUrl = String.fromEnvironment(
    'YOUMATE_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com',
  );

  static const authApiBaseUrl = String.fromEnvironment(
    'YOUMATE_AUTH_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com/authentication/',
  );
  static const profileApiBaseUrl = String.fromEnvironment(
    'YOUMATE_PROFILE_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com/profile/',
  );
  static const communicationApiBaseUrl = String.fromEnvironment(
    'YOUMATE_COMMUNICATION_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com/communication/',
  );
  static const workspaceApiBaseUrl = String.fromEnvironment(
    'YOUMATE_WORKSPACE_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com/workspace/',
  );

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
