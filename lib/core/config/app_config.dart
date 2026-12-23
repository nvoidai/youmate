/// Runtime configuration for the YouMate mobile client.
class AppConfig {
  AppConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'YOUMATE_API_BASE_URL',
    defaultValue: 'https://api.nvoidai.com',
  );

  static const mapsSdkConfigured = bool.fromEnvironment(
    'GOOGLE_MAPS_SDK_CONFIGURED',
    defaultValue: false,
  );
}
