/// API configuration for local dev and production (Railway).
///
/// Build the Android APK with your Railway URL:
/// flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-APP.up.railway.app/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  static String get authLogin => '$baseUrl/auth/login';
  static String get authRegister => '$baseUrl/auth/register';
  static String get plants => '$baseUrl/plants';
  static String get requests => '$baseUrl/requests';
  static String get reviews => '$baseUrl/reviews';
  static String get health => '$baseUrl/health';
}
