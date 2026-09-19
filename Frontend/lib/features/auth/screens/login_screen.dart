import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import 'forgot_password_screen.dart';
import '../../student/screens/dashboard/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGIN FUNCTION
  // ============================================================

  Future<void> _login() async {
    // Remove keyboard
    FocusScope.of(context).unfocus();

    // Validate email
    if (emailController.text.trim().isEmpty) {
      _showMessage('Please enter your email');
      return;
    }

    // Validate password
    if (passwordController.text.isEmpty) {
      _showMessage('Please enter your password');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ========================================================
      // CALL BACKEND LOGIN API
      // ========================================================

      final result = await ApiService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // ========================================================
      // GET USER + TOKEN
      // ========================================================

      final user = result['user'];
      final token = result['token'];

      // Check response
      if (user == null || token == null) {
        throw Exception('Invalid login response from server');
      }

      // ========================================================
      // SAVE LOGIN DATA LOCALLY
      // ========================================================

      await StorageService.saveLoginData(
        token: token.toString(),
        role: user['role'].toString(),
        name: user['name'].toString(),
        email: user['email'].toString(),
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      // ========================================================
      // ROLE DETECTION
      // ========================================================

      final role = user['role'].toString().toLowerCase();

      // ========================================================
      // STUDENT
      // ========================================================

      if (role == 'student') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const StudentHomeScreen(),
          ),
        );

        return;
      }

      // ========================================================
      // OTHER ROLES - TEMPORARY
      // ========================================================

      _showMessage(
        'Login successful • Role: ${user['role']}',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // ============================================================
  // SHOW MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 65),

              // ==================================================
              // LOGO
              // ==================================================

              Center(
                child: Container(
                  width: 90,
                  height: 90,

                  decoration: BoxDecoration(
                    color: const Color(0xFF485AC5),
                    borderRadius: BorderRadius.circular(25),
                  ),

                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),

              const SizedBox(height: 38),

              // ==================================================
              // TITLE
              // ==================================================

              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20232B),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Login to your Classora account',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF9CA1AA),
                ),
              ),

              const SizedBox(height: 42),

              // ==================================================
              // EMAIL LABEL
              // ==================================================

              const Text(
                'Email',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292D36),
                ),
              ),

              const SizedBox(height: 10),

              // ==================================================
              // EMAIL FIELD
              // ==================================================

              TextField(
                controller: emailController,

                keyboardType: TextInputType.emailAddress,

                decoration: InputDecoration(
                  hintText: 'Enter your email',

                  prefixIcon: const Icon(
                    Icons.email_outlined,
                  ),

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF485AC5),
                      width: 2,
                    ),
                  ),

                  contentPadding:
                      const EdgeInsets.symmetric(
                    vertical: 18,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ==================================================
              // PASSWORD LABEL
              // ==================================================

              const Text(
                'Password',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292D36),
                ),
              ),

              const SizedBox(height: 10),

              // ==================================================
              // PASSWORD FIELD
              // ==================================================

              TextField(
                controller: passwordController,

                obscureText: obscurePassword,

                decoration: InputDecoration(
                  hintText: 'Enter your password',

                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword =
                            !obscurePassword;
                      });
                    },

                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF485AC5),
                      width: 2,
                    ),
                  ),

                  contentPadding:
                      const EdgeInsets.symmetric(
                    vertical: 18,
                  ),
                ),

                onSubmitted: (_) {
                  if (!isLoading) {
                    _login();
                  }
                },
              ),

              const SizedBox(height: 35),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const ForgotPasswordScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: Color(0xFF485AC5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ==================================================
              // LOGIN BUTTON
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 60,

                child: ElevatedButton(
                  onPressed: isLoading ? null : _login,

                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF485AC5),

                    disabledBackgroundColor:
                        const Color(0xFF9DA5D8),

                    foregroundColor: Colors.white,

                    elevation: 2,

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),

                  child: isLoading
                      ? const SizedBox(
                          width: 25,
                          height: 25,

                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Login',

                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 35),

              // ==================================================
              // SIGN UP
              // ==================================================

              Center(
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF444850),
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        // Signup screen will be added next.
                      },

                      child: const Text(
                        'Sign Up',

                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF485AC5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}