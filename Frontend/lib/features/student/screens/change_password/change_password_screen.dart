import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final current = currentController.text.trim();
    final next = newController.text.trim();
    final confirm = confirmController.text.trim();
    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      _message('Please fill all fields.');
    } else if (next.length < 6) {
      _message('New password must contain at least 6 characters.');
    } else if (next != confirm) {
      _message('New passwords do not match.');
    } else {
      _message('Password validation successful.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.lock_reset_rounded, size: 55, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 15),
          const Center(child: Text('Update your password', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
          const SizedBox(height: 7),
          Text('Create a strong password to keep your account secure.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 30),
          _field(currentController, 'Current Password'),
          const SizedBox(height: 15),
          _field(newController, 'New Password'),
          const SizedBox(height: 15),
          _field(confirmController, 'Confirm New Password'),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: FilledButton(onPressed: _submit, child: const Text('Update Password')),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: const Icon(Icons.visibility_off_outlined),
      ),
    );
  }
}
