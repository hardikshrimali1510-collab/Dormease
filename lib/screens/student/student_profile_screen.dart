import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  void _showEditProfileModal(BuildContext context, DormService service) {
    final student = service.currentUser;
    final nameController = TextEditingController(text: student?.name ?? '');
    final phoneController = TextEditingController(text: student?.phone ?? '');
    final addressController = TextEditingController(text: student?.address ?? '');
    final emergencyController = TextEditingController(text: student?.emergencyContact ?? '');
    final guardianNameController = TextEditingController(text: student?.guardianName ?? '');
    final guardianPhoneController = TextEditingController(text: student?.guardianPhone ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Edit Profile Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                const SizedBox(height: 16),

                TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name *')),
                const SizedBox(height: 12),
                TextFormField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number')),
                const SizedBox(height: 12),
                TextFormField(controller: addressController, decoration: const InputDecoration(labelText: 'Address')),
                const SizedBox(height: 12),
                TextFormField(controller: emergencyController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Emergency Contact')),
                const SizedBox(height: 12),
                TextFormField(controller: guardianNameController, decoration: const InputDecoration(labelText: 'Guardian Name')),
                const SizedBox(height: 12),
                TextFormField(controller: guardianPhoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Guardian Phone')),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.trim().isNotEmpty && student != null) {
                        final updatedUser = student.copyWith(
                          name: nameController.text.trim(),
                          phone: phoneController.text.trim(),
                          address: addressController.text.trim(),
                          emergencyContact: emergencyController.text.trim(),
                          guardianName: guardianNameController.text.trim(),
                          guardianPhone: guardianPhoneController.text.trim(),
                        );

                        service.updateStudentProfile(updatedUser);

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
                        );
                      }
                    },
                    child: const Text('Save Profile Changes'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final student = service.currentUser;

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Profile Avatar & Main Info
                CircleAvatar(
                  radius: 45,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Text(
                    student?.name.isNotEmpty == true ? student!.name[0].toUpperCase() : 'S',
                    style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  student?.name ?? 'Karan Sharma',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                ),
                Text(
                  'Roll No: ${student?.rollNumber ?? 'DE-2023-104'}',
                  style: const TextStyle(color: AppTheme.slateText),
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8)),
                  onPressed: () => _showEditProfileModal(context, service),
                ),
                const SizedBox(height: 20),

                // Details Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _infoTile(Icons.email_outlined, 'Email', student?.email ?? 'karan@dormease.com'),
                        _infoTile(Icons.phone_outlined, 'Phone', student?.phone ?? '+91 9876543210'),
                        _infoTile(Icons.meeting_room_outlined, 'Room & Block', 'Room ${student?.roomNumber ?? '302'} (${student?.block ?? 'Block B'})'),
                        _infoTile(Icons.home_outlined, 'Address', student?.address ?? '123 Park Street, New Delhi'),
                        _infoTile(Icons.contact_phone_outlined, 'Emergency Contact', student?.emergencyContact ?? '+91 9876500000'),
                        _infoTile(Icons.person_pin_outlined, 'Guardian', '${student?.guardianName ?? 'Rajesh Sharma'} (${student?.guardianPhone ?? '+91 9876500001'})'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ListTile(
                  leading: const Icon(Icons.lock_outline, color: AppTheme.primaryBlue),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(context, '/forgot-password');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.slateText)),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.darkNavyText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
