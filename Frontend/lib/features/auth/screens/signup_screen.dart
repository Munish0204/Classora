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
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Role-specific controllers
  final _rollNumberController = TextEditingController(); // student
  final _employeeIdController = TextEditingController(); // teacher/staff
  final _wardRollNumberController = TextEditingController(); // parent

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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _rollNumberController.dispose();
    _employeeIdController.dispose();
    _wardRollNumberController.dispose();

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
      // NOTE: these are new optional params — add them to
      // AuthProvider.register() and thread them into your API call.
      rollNumber: _role == 'student'
          ? _rollNumberController.text.trim()
          : '',
      employeeId: _role == 'teacher'
          ? _employeeIdController.text.trim()
          : null,
      wardRollNumber: _role == 'parent'
          ? _wardRollNumberController.text.trim()
          : null,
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

  /// Builds the field that depends on the selected role.
  /// Student -> Roll Number, Teacher -> Employee ID, Parent -> Ward's Roll Number.
  Widget _buildRoleSpecificField() {
    late final String label;
    late final String hint;
    late final IconData icon;
    late final TextEditingController controller;
    late final TextInputType keyboardType;

    switch (_role) {
      case 'teacher':
        label = 'Employee ID';
        hint = 'Enter your employee ID';
        icon = Icons.badge_outlined;
        controller = _employeeIdController;
        keyboardType = TextInputType.text;
        break;
      case 'parent':
        label = "Ward's Roll Number";
        hint = "Enter your child's roll number";
        icon = Icons.family_restroom_outlined;
        controller = _wardRollNumberController;
        keyboardType = TextInputType.text;
        break;
      case 'student':
      default:
        label = 'Roll Number';
        hint = 'Enter your roll number';
        icon = Icons.confirmation_number_outlined;
        controller = _rollNumberController;
        keyboardType = TextInputType.text;
        break;
    }

    return Column(
      key: ValueKey<String>(_role), // drives the switch animation
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 15, color: _textDark),
          decoration: _fieldDecoration(hint: hint, icon: icon),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'This field is required';
            }

            return null;
          },
        ),
        const SizedBox(height: 20),
      ],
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

                    _fieldLabel('Role'),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: _role,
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

                    // Role-dependent field (Roll Number / Employee ID / Ward's Roll Number)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(
                        opacity: animation,
                        child: SizeTransition(
                          sizeFactor: animation,
                          axisAlignment: -1,
                          child: child,
                        ),
                      ),
                      child: _buildRoleSpecificField(),
                    ),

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
                              _primaryColor.withValues(alpha: 0.6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ).copyWith(
                          overlayColor: WidgetStateProperty.all(
                            Colors.white.withValues(alpha: 0.08),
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