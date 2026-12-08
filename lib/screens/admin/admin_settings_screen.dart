import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _autoApproveVerifiedPayments = true;
  bool _emailAlerts = true;
  bool _maintenanceAutoAssign = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('DormEase Admin Portal Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto-Approve Verified Payments'),
                  subtitle: const Text('Automatically confirm bookings when payment is verified'),
                  value: _autoApproveVerifiedPayments,
                  onChanged: (val) => setState(() => _autoApproveVerifiedPayments = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Email Alerts & Notifications'),
                  subtitle: const Text('Receive instant emails for new booking requests and complaints'),
                  value: _emailAlerts,
                  onChanged: (val) => setState(() => _emailAlerts = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Auto-Assign Maintenance Complaints'),
                  subtitle: const Text('Automatically assign staff based on category'),
                  value: _maintenanceAutoAssign,
                  onChanged: (val) => setState(() => _maintenanceAutoAssign = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
