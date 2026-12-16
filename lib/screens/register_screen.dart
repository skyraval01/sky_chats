import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  final AuthService _authService = AuthService();

  bool obscure = true;
  bool isLoading = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String getAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'This email is already registered. Please login.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'operation-not-allowed':
        return 'Enable Email/Password in Firebase Authentication.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Registration failed. Please try again.';
    }
  }

  Future<void> register() async {
    final nameValue = name.text.trim();
    final emailValue = email.text.trim();
    final passwordValue = password.text;

    if (nameValue.isEmpty || emailValue.isEmpty || passwordValue.isEmpty) {
      showMessage('Please complete all fields.');
      return;
    }

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailPattern.hasMatch(emailValue)) {
      showMessage('Please enter a valid email address.');
      return;
    }

    if (passwordValue.length < 6) {
      showMessage('Password must be at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      await _authService.register(
        name: nameValue,
        email: emailValue,
        password: passwordValue,
      );

      if (!mounted) return;

      showMessage('Account created successfully!');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) showMessage(getAuthError(e));
    } catch (e) {
      if (mounted) {
        showMessage(
          'Registration failed. Check your Firestore connection and security rules.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 15, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create account',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Join SkyVoice and start a conversation.',
                style: TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 30),

              const Text(
                'Full name',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 9),
              CustomTextField(
                hint: 'Enter your name',
                icon: Icons.person_outline,
                controller: name,
              ),

              const SizedBox(height: 18),

              const Text(
                'Email address',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 9),
              CustomTextField(
                hint: 'Enter your email',
                icon: Icons.email_outlined,
                controller: email,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 18),

              const Text(
                'Password',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 9),
              CustomTextField(
                hint: 'Create a password',
                icon: Icons.lock_outline,
                controller: password,
                obscureText: obscure,
                suffix: IconButton(
                  onPressed: () {
                    setState(() => obscure = !obscure);
                  },
                  icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                ),
              ),

              const SizedBox(height: 25),

              CustomButton(
                text: isLoading ? 'Creating account...' : 'Create account',
                onPressed: isLoading ? () {} : register,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? '),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
