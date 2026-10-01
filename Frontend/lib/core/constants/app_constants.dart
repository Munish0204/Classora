class AppConstants {
  static const String appName = 'Classora';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api';
  static const String localBaseUrl = 'http://localhost:8000/api';

  // For Android emulators, 10.0.2.2 points back to the host machine.
  // For a physical Android/iPhone device on the same network, pass:
  // --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8000/api
  static String resolveBaseUrl({String? override}) {
    final envValue = String.fromEnvironment('API_BASE_URL');
    final value = override ?? envValue;

    if (value.isNotEmpty) {
      return value;
    }

    return androidEmulatorBaseUrl;
  }

  static String get baseUrl => resolveBaseUrl();

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String teacherRegisterEndpoint = '/teacher/register';
  static const String meEndpoint = '/auth/me';
}