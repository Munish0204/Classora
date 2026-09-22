import 'package:flutter/material.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/student/screens/dashboard/home_screen.dart';
import 'app_routes.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.login:
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    case AppRoutes.studentHome:
      return MaterialPageRoute(builder: (_) => const StudentHomeScreen());
    case AppRoutes.splash:
    default:
      return MaterialPageRoute(builder: (_) => const SplashScreen());
  }
}