import 'package:flutter/material.dart';

import '../../repositories/teacher_auth_repository.dart';

class StaffForgotPasswordScreen extends StatefulWidget {
  const StaffForgotPasswordScreen({super.key});

  @override
  State<StaffForgotPasswordScreen> createState() => _StaffForgotPasswordScreenState();
}

class _StaffForgotPasswordScreenState extends State<StaffForgotPasswordScreen> {
  final emailController = TextEditingController();
  final repository = TeacherAuthRepository();
  bool isLoading = false;

  @override
  void dispose() { emailController.dispose(); super.dispose(); }

  Future<void> sendResetLink() async {
    if (emailController.text.trim().isEmpty) { showMessage('Please enter your email'); return; }
    setState(() => isLoading = true);
    try {
      final result = await repository.forgotPassword(emailController.text);
      if (mounted) showMessage(result['message']?.toString() ?? 'If the account exists, a password reset link has been sent.');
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
      appBar: AppBar(title: const Text('Forgot Password'), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 25),
          Center(child: Container(width: 94, height: 94, decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(25)), child: const Icon(Icons.lock_reset_rounded, color: Colors.white, size: 48))),
          const SizedBox(height: 35),
          const Text('Forgot Password?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text("Enter your staff account email and we'll send you a link to reset your password.", style: TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF7A8AA0))),
          const SizedBox(height: 38),
          const Text('Email', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 9),
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(hintText: 'Enter your email', prefixIcon: const Icon(Icons.email_outlined), filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(vertical: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE0E7EF))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: primaryColor, width: 2)))),
          const SizedBox(height: 28),
          SizedBox(width: double.infinity, height: 60, child: ElevatedButton(onPressed: isLoading ? null : sendResetLink, style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Send Reset Link', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)))),
        ]),
      ),
    );
  }
}
