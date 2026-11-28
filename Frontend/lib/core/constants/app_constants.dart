class AppConstants {
  static const String appName = 'Classora';
  static const String lanBaseUrl = 'http://10.54.148.249:8000/api';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api';

  static String resolveBaseUrl({String? override}) {
    final envValue = String.fromEnvironment('API_BASE_URL');
    final value = override ?? envValue;

    if (value.isNotEmpty) {
      return value;
    }

    return lanBaseUrl;
  }

  static String get baseUrl => resolveBaseUrl();

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String teacherRegisterEndpoint = '/teacher/register';
  static const String meEndpoint = '/auth/me';
}