import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Change password')),
        body: const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Update your account password securely.'),
        ),
      );
}