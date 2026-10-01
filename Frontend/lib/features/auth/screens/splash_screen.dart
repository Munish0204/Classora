import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../../student/screens/dashboard/home_screen.dart';
import '../../teacher/screens/teacher_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Modern color palette (matches LoginScreen / SignupScreen)
  static const _primaryColor = Color(0xFF6366F1); // indigo-500
  static const _primaryDark = Color(0xFF4F46E5); // indigo-600
  static const _bgColor = Color(0xFFF8FAFC); // slate-50
  static const _textDark = Color(0xFF0F172A); // slate-900
  static const _textGrey = Color(0xFF64748B); // slate-500

  @override
  void initState() {
    super.initState();

    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    final auth = context.read<AuthProvider>();

    await auth.checkAuth();

    if (!mounted) return;

    if (auth.isAuthenticated) {
      if (auth.user?.role == 'teacher') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const TeacherHomeScreen(),
          ),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const StudentHomeScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_primaryColor, _primaryDark],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withValues(alpha: 0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 55,
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Classora',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: _textDark,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Smart Classroom Management',
              style: TextStyle(
                color: _textGrey,
                fontSize: 14.5,
              ),
            ),

            const SizedBox(height: 36),

            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: _primaryColor,
                strokeWidth: 2.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}