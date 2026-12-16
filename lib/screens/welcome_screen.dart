import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              const Spacer(),
              Container(
                height: 210,
                width: 210,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  size: 105,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 38),
              const Text(
                'Stay connected\nwith everyone',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Simple, fast and secure messaging.\nStart a conversation with people you care about.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.grey,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              CustomButton(
                text: 'Create an account',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'I already have an account',
                outlined: true,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
