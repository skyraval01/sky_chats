import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'welcome_screen.dart';
import 'privacy_security_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget option(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.dark,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
      onTap: onTap,
    );
  }

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await AuthService().logout();

      if (!context.mounted) return;

      // AuthGate will automatically show LoginScreen.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Logged out successfully')));
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder(
        stream: AuthService().getUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load profile: ${snapshot.error}'),
            );
          }

          final data = snapshot.data?.data() ?? {};
          final name = data['name'] ?? 'SkyVoice User';
          final email = data['email'] ?? '';
          final photoPath = data['photoPath'] ?? '';

          final File? profileFile =
              photoPath.isNotEmpty && File(photoPath).existsSync()
              ? File(photoPath)
              : null;

          return Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'My Profile',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                CircleAvatar(
                  radius: 45,
                  backgroundColor: AppColors.primaryLight,
                  backgroundImage: profileFile != null
                      ? FileImage(profileFile)
                      : null,
                  child: profileFile == null
                      ? const Icon(
                          Icons.person,
                          size: 50,
                          color: AppColors.primary,
                        )
                      : null,
                ),

                const SizedBox(height: 14),
                Text(
                  name.toString(),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email.toString(),
                  style: const TextStyle(color: AppColors.grey),
                ),

                const SizedBox(height: 28),

                option(context, Icons.person_outline, 'Edit profile', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                }),

                option(
                  context,
                  Icons.notifications_none,
                  'Notifications',
                  () {},
                ),

                option(context, Icons.lock_outline, 'Privacy & security', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacySecurityScreen(),
                    ),
                  );
                }),

                option(context, Icons.settings_outlined, 'Settings', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                }),

                option(context, Icons.help_outline, 'Help & support', () {}),

                const Spacer(),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout, color: AppColors.red),
                  title: const Text(
                    'Log out',
                    style: TextStyle(
                      color: AppColors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => logout(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
