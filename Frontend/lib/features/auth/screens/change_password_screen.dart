import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import '../../../core/services/api_service.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ChangePasswordForm();
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();
  bool isSubmitting = false;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  String _text(String key) => AppLocalizations.text(
        key,
      context.read<LanguageProvider>().languageCode,
      );

  Future<void> _submit() async {
    final current = currentController.text;
    final next = newController.text;
    final confirm = confirmController.text;
    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      _message(_text('fill_all_fields'));
      return;
    }
    if (next.length < 6) {
      _message(_text('password_min_length'));
      return;
    }
    if (next != confirm) {
      _message(_text('passwords_do_not_match'));
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final response = await ApiService.put('/auth/change-password', {
        'currentPassword': current,
        'newPassword': next,
      });
      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Password change failed');
      }
      currentController.clear();
      newController.clear();
      confirmController.clear();
      _message(_text('password_changed'));
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: Text(_text('change_password')),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.lock_reset_rounded,
              size: 55, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 15),
          Center(
            child: Text(_text('update_password'),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 7),
          Text(_text('password_security_hint'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 30),
          _field(currentController, _text('current_password')),
          const SizedBox(height: 15),
          _field(newController, _text('new_password')),
          const SizedBox(height: 15),
          _field(confirmController, _text('confirm_new_password')),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(_text('update_password_action')),
            ),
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
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      ),
    );
  }
}