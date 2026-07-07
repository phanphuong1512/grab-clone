import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';

/// Settings screen
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _darkMode = false;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Notifications
          _SectionHeader(title: 'Notifications'),
          SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive push notifications'),
            value: _pushNotifications,
            onChanged: (v) => setState(() => _pushNotifications = v),
            activeColor: AppColors.grabGreen,
          ),
          SwitchListTile(
            title: const Text('Email Notifications'),
            subtitle: const Text('Receive email updates'),
            value: _emailNotifications,
            onChanged: (v) => setState(() => _emailNotifications = v),
            activeColor: AppColors.grabGreen,
          ),
          const Divider(),

          // Appearance
          _SectionHeader(title: 'Appearance'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: _darkMode,
            onChanged: (v) => setState(() => _darkMode = v),
            activeColor: AppColors.grabGreen,
          ),
          ListTile(
            title: const Text('Language'),
            subtitle: Text(_language),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Select Language'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: ['English', 'Vietnamese', 'Chinese'].map((lang) {
                      return RadioListTile<String>(
                        title: Text(lang),
                        value: lang,
                        groupValue: _language,
                        activeColor: AppColors.grabGreen,
                        onChanged: (v) {
                          setState(() => _language = v!);
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
          const Divider(),

          // Privacy & Security
          _SectionHeader(title: 'Privacy & Security'),
          ListTile(
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Two-Factor Authentication'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () {},
          ),
          const Divider(),

          // About
          _SectionHeader(title: 'About'),
          ListTile(
            title: const Text('App Version'),
            trailing: Text('1.0.0', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey500)),
          ),
          ListTile(
            title: const Text('Licenses'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey400),
            onTap: () => showLicensePage(context: context),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.grabGreen,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
