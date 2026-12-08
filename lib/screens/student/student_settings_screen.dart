import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class StudentSettingsScreen extends StatefulWidget {
  const StudentSettingsScreen({super.key});

  @override
  State<StudentSettingsScreen> createState() => _StudentSettingsScreenState();
}

class _StudentSettingsScreenState extends State<StudentSettingsScreen> {
  bool _emailNotifications = true;
  bool _pushAlerts = true;

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.apartment_rounded, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('About DormEase'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DormEase v1.0.0+1', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              'DormEase is a modern, comprehensive Dormitory and Hostel Management System designed for students and wardens. Features real-time room booking, fee payments, complaint tracking, and notice announcements.',
              style: TextStyle(fontSize: 13, color: AppTheme.slateText),
            ),
          ],
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Notification Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notification Alerts'),
                  subtitle: const Text('Receive instant notifications for booking approvals & notices'),
                  value: _pushAlerts,
                  onChanged: (val) {
                    setState(() => _pushAlerts = val);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(val ? 'Push alerts enabled' : 'Push alerts disabled')),
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Send fee payment receipts and updates to email'),
                  value: _emailNotifications,
                  onChanged: (val) {
                    setState(() => _emailNotifications = val);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(val ? 'Email notifications enabled' : 'Email notifications disabled')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('App Information & Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: AppTheme.primaryBlue),
                  title: const Text('About DormEase'),
                  subtitle: const Text('Version 1.0.0+1 • System Information'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showAboutDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryBlue),
                  title: const Text('Privacy Policy & Rules'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Hostel Privacy Rules are up to date.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
