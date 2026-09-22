import 'package:flutter/material.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Reset password')),
        body: const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Enter the verification code sent to your email.'),
        ),
      );
}