import 'package:flutter/material.dart';

import '../../repositories/teacher_auth_repository.dart';
import '../dashboard/teacher_dashboard.dart';
import 'staff_forgot_password_screen.dart';
import 'staff_signup_screen.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final repository = TeacherAuthRepository();
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty || passwordController.text.isEmpty) {
      showMessage('Please enter your email and password');
      return;
    }
    setState(() => isLoading = true);
    try {
      final result = await repository.login(
        email: emailController.text,
        password: passwordController.text,
      );
      if (!mounted) return;
      final user = result['user'];
      final teacherName = user is Map<String, dynamic>
          ? user['name']?.toString().trim()
          : null;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TeacherDashboardScreen(
            teacherName: teacherName == null || teacherName.isEmpty
                ? 'Teacher'
                : teacherName,
          ),
        ),
      );
    } catch (error) {
      if (mounted) showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 48),
            Center(child: Container(width: 94, height: 94, decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(25)), child: const Icon(Icons.school_rounded, color: Colors.white, size: 52))),
            const SizedBox(height: 14),
            const Center(child: Text('Staff Login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: primaryColor))),
            const SizedBox(height: 38),
            const Text('Welcome Back!', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: Color(0xFF15182B))),
            const SizedBox(height: 7),
            const Text('Login to your Classora account', style: TextStyle(fontSize: 16, color: Color(0xFF7A8AA0))),
            const SizedBox(height: 42),
            _label('Email'),
            _input(controller: emailController, hint: 'Enter your email', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 25),
            _label('Password'),
            _input(controller: passwordController, hint: 'Enter your password', icon: Icons.lock_outline_rounded, obscureText: obscurePassword, suffix: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffForgotPasswordScreen())), child: const Text('Forgot password?', style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600)))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 62, child: ElevatedButton(onPressed: isLoading ? null : login, style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Login', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))),
            const SizedBox(height: 29),
            Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text("Don't have an account? ", style: TextStyle(fontSize: 14, color: Color(0xFF8492A6))), GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffSignupScreen())), child: const Text('Sign Up', style: TextStyle(color: primaryColor, fontSize: 14, fontWeight: FontWeight.w700)))])),
          ]),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF272B3A))));

  Widget _input({required TextEditingController controller, required String hint, required IconData icon, bool obscureText = false, Widget? suffix, TextInputType? keyboardType}) => TextField(controller: controller, obscureText: obscureText, keyboardType: keyboardType, decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: const Color(0xFF7C8BA0)), suffixIcon: suffix, filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE0E7EF))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2))));
}
