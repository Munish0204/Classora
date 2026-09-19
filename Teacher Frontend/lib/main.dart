import 'package:flutter/material.dart';

import 'teacher/screens/auth/staff_login_screen.dart';

void main() {
  runApp(const TeacherFrontendApp());
}

class TeacherFrontendApp extends StatelessWidget {
  const TeacherFrontendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classora Teacher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769E0)),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        useMaterial3: true,
      ),
      home: const StaffLoginScreen(),
    );
  }
}
