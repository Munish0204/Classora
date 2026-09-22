import 'package:flutter/material.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onSubmit,
        child: const Text('Sign in'),
      );
}