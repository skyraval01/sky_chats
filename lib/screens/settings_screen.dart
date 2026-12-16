import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool messagePreview = true;
  bool readReceipts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('MESSAGES', style: TextStyle(color: AppColors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Notifications'),
            subtitle: const Text('Receive new message alerts'),
            activeColor: AppColors.primary,
            value: notifications,
            onChanged: (value) => setState(() => notifications = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Message preview'),
            subtitle: const Text('Show message text in notifications'),
            activeColor: AppColors.primary,
            value: messagePreview,
            onChanged: (value) => setState(() => messagePreview = value),
          ),
          const Divider(height: 30),
          const Text('PRIVACY', style: TextStyle(color: AppColors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Read receipts'),
            subtitle: const Text('Let others know when you read messages'),
            activeColor: AppColors.primary,
            value: readReceipts,
            onChanged: (value) => setState(() => readReceipts = value),
          ),
          const Divider(height: 30),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline, color: AppColors.primary),
            title: const Text('About Ping'),
            subtitle: const Text('Version 1.0.0 · UI demo'),
          ),
        ],
      ),
    );
  }
}
