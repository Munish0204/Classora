import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _schoolController = TextEditingController();
  final _classController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _academicYearController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String _role = 'student';

  // Modern color palette (matches LoginScreen)
  static const _primaryColor = Color(0xFF6366F1); // indigo-500
  static const _primaryDark = Color(0xFF4F46E5); // indigo-600
  static const _bgColor = Color(0xFFF8FAFC); // slate-50
  static const _textDark = Color(0xFF0F172A); // slate-900
  static const _textGrey = Color(0xFF64748B); // slate-500
  static const _fieldBg = Colors.white;
  static const _borderColor = Color(0xFFE2E8F0); // slate-200

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _schoolController.dispose();
    _classController.dispose();
    _rollNumberController.dispose();
    _academicYearController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();

    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      role: _role,
      schoolName: _schoolController.text.trim(),
      className: _classController.text.trim(),
      rollNumber: _rollNumberController.text.trim(),
      academicYear: _academicYearController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _textDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Text('Account created successfully'),
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            auth.error ?? 'Registration failed',
          ),
        ),
      );
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _textGrey,
        fontSize: 15,
      ),
      filled: true,
      fillColor: _fieldBg,
      prefixIcon: Icon(icon, color: _textGrey, size: 21),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primaryColor, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.6),
      ),
      errorStyle: const TextStyle(
        color: Color(0xFFDC2626),
        fontSize: 12.5,
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: _textDark,
        fontSize: 14,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: _textDark,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        backgroundColor: _bgColor,
        surfaceTintColor: _bgColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: _textDark),
      ),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Join Classora',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Create your classroom account',
                      style: TextStyle(
                        color: _textGrey,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _fieldLabel('Full Name'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      decoration: _fieldDecoration(
                        hint: 'Enter your name',
                        icon: Icons.person_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter your name';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Email'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      decoration: _fieldDecoration(
                        hint: 'Enter your email',
                        icon: Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter your email';
                        }

                        if (!value.contains('@')) {
                          return 'Enter a valid email';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Phone'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      decoration: _fieldDecoration(
                        hint: 'Enter phone number',
                        icon: Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_role == 'student') ...[
                      _fieldLabel('School'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _schoolController,
                        style: const TextStyle(fontSize: 15, color: _textDark),
                        decoration: _fieldDecoration(
                          hint: 'Enter school name',
                          icon: Icons.school_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _fieldLabel('Class'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _classController,
                        style: const TextStyle(fontSize: 15, color: _textDark),
                        decoration: _fieldDecoration(
                          hint: 'Enter class',
                          icon: Icons.class_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _fieldLabel('Roll Number'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _rollNumberController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 15, color: _textDark),
                        decoration: _fieldDecoration(
                          hint: 'Enter roll number',
                          icon: Icons.badge_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _fieldLabel('Academic Year'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _academicYearController,
                        style: const TextStyle(fontSize: 15, color: _textDark),
                        decoration: _fieldDecoration(
                          hint: 'Example: 2024 - 2025',
                          icon: Icons.calendar_month_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    _fieldLabel('Role'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _role,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _textGrey,
                      ),
                      dropdownColor: _fieldBg,
                      decoration: _fieldDecoration(
                        hint: '',
                        icon: Icons.badge_outlined,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'student',
                          child: Text('Student'),
                        ),
                        DropdownMenuItem(
                          value: 'teacher',
                          child: Text('Teacher'),
                        ),
                        DropdownMenuItem(
                          value: 'parent',
                          child: Text('Parent'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _role = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      decoration: _fieldDecoration(
                        hint: 'Create password',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: _textGrey,
                            size: 21,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter a password';
                        }

                        if (value.length < 6) {
                          return 'Minimum 6 characters';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Confirm Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      style: const TextStyle(fontSize: 15, color: _textDark),
                      decoration: _fieldDecoration(
                        hint: 'Confirm your password',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: _textGrey,
                            size: 21,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          disabledBackgroundColor:
                              _primaryColor.withOpacity(0.6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ).copyWith(
                          overlayColor: WidgetStateProperty.all(
                            Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
