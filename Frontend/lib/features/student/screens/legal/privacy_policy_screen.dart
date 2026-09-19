import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Text(
          'Classora Privacy Policy\n\nLast updated: September 2026\n\n1. Information We Collect\n\nClassora may store information required to provide educational services, including academic and account information.\n\n2. How Information Is Used\n\nInformation is used to provide classroom services and support students.\n\n3. Data Security\n\nReasonable security measures should protect account information.\n\n4. Data Sharing\n\nInformation may be accessible to authorized school staff according to institution permissions.\n\n5. Contact\n\nFor privacy questions, contact your school administrator or Classora support.',
          style: TextStyle(fontSize: 15, height: 1.5),
        ),
      ),
    );
  }
}
