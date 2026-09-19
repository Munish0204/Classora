import 'package:flutter/material.dart';

import '../../repositories/teacher_auth_repository.dart';

class StaffSignupScreen extends StatefulWidget {
  const StaffSignupScreen({super.key});

  @override
  State<StaffSignupScreen> createState() => _StaffSignupScreenState();
}

class _StaffSignupScreenState extends State<StaffSignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final employeeIdController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final repository = TeacherAuthRepository();
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose(); emailController.dispose(); employeeIdController.dispose(); passwordController.dispose(); confirmPasswordController.dispose(); super.dispose();
  }

  Future<void> signup() async {
    if ([nameController, emailController, employeeIdController, passwordController, confirmPasswordController].any((controller) => controller.text.trim().isEmpty)) {
      showMessage('Please fill all fields'); return;
    }
    if (passwordController.text != confirmPasswordController.text) { showMessage('Passwords do not match'); return; }
    setState(() => isLoading = true);
    try {
      await repository.register(name: nameController.text, email: emailController.text, employeeId: employeeIdController.text, password: passwordController.text);
      if (!mounted) return;
      showMessage('Staff account created successfully');
      Navigator.pop(context);
    } catch (error) {
      if (mounted) showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally { if (mounted) setState(() => isLoading = false); }
  }

  void showMessage(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text('Staff Sign Up'), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 15, 24, 30),
        child: Column(children: [
          Container(width: 78, height: 78, decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 38)),
          const SizedBox(height: 20),
          const Text('Create Staff Account', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          const Text('Register your Classora staff account', style: TextStyle(color: Color(0xFF7A8AA0))),
          const SizedBox(height: 30),
          _field('Full Name', nameController, 'Enter your full name', Icons.person_outline),
          _field('Employee ID', employeeIdController, 'Enter employee ID', Icons.badge_outlined),
          _field('Email', emailController, 'Enter your email', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
          _field('Password', passwordController, 'Create a password', Icons.lock_outline, obscureText: obscurePassword, suffix: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
          _field('Confirm Password', confirmPasswordController, 'Confirm your password', Icons.lock_outline, obscureText: obscureConfirmPassword, suffix: IconButton(onPressed: () => setState(() => obscureConfirmPassword = !obscureConfirmPassword), icon: Icon(obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 58, child: ElevatedButton(onPressed: isLoading ? null : signup, style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)))),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, String hint, IconData icon, {bool obscureText = false, Widget? suffix, TextInputType? keyboardType}) => Padding(padding: const EdgeInsets.only(bottom: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))), TextField(controller: controller, obscureText: obscureText, keyboardType: keyboardType, decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: const Color(0xFF7C8BA0)), suffixIcon: suffix, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE0E7EF))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE0E7EF))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2))))]));
}
