class AppConstants {
  static const String appName = 'Classora';

  // Use the development computer's LAN address for the connected Android device.
  // Override when the network address changes:
  // --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.13.178.249:8000/api',
  );

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String teacherRegisterEndpoint = '/teacher/register';
  static const String meEndpoint = '/auth/me';
}