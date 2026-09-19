import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Text(
          'Classora Terms & Conditions\n\nLast updated: September 2026\n\n1. Acceptance of Terms\n\nBy using Classora, you agree to follow these terms and the rules established by your educational institution.\n\n2. Account Usage\n\nStudents are responsible for maintaining the security of their account credentials.\n\n3. Educational Content\n\nEducational content is provided by the educational institution.\n\n4. Acceptable Use\n\nClassora should be used only for legitimate educational purposes.\n\n5. Changes to Terms\n\nThese terms may be updated when necessary.',
          style: TextStyle(fontSize: 15, height: 1.5),
        ),
      ),
    );
  }
}
