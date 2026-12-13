import 'package:admin_web/views/screens/department_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

 @override
Widget build(BuildContext context) {
  return Align(
    alignment: Alignment.topLeft,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          _buildProfileCard(),
          _buildDepartmentCard(context),
        ],
      ),
    ),
  );
}

  // ---------------- PROFILE ----------------
 Widget _buildProfileCard() {
  final user = FirebaseAuth.instance.currentUser;

  return _cardWrapper(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Admin Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Name: ${user?.displayName ?? 'Admin'}',
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          'Email: ${user?.email ?? 'Not available'}',
          style: const TextStyle(color: Colors.white),
        ),
      ],
    ),
  );
}

  // ---------------- PASSWORD ----------------
  // Widget _buildPasswordCard() {
  //   return _cardWrapper(
  //     child: const Text(
  //       'Change Password\nNew Password\nConfirm Password',
  //       style: TextStyle(color: Colors.white),
  //     ),
  //   );
  // }

  // // ---------------- NOTIFICATION ----------------
  // Widget _buildNotificationCard() {
  //   return _cardWrapper(
  //     child: const Text(
  //       'Notification\nEmail notifications on/off',
  //       style: TextStyle(color: Colors.white),
  //     ),
  //   );
  // }

  // ---------------- DEPARTMENTS ----------------
  Widget _buildDepartmentCard(BuildContext context) {
  return _cardWrapper(
    child: ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DepartmentsPage(),
          ),
        );
      },
      title: const Text(
        'Manage Departments',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      subtitle: const Text(
        'Add and manage hospital departments',
        style: TextStyle(color: Colors.white70),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54),
    ),
  );
}


  // ---------------- COMMON CARD ----------------
  Widget _cardWrapper({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  // ---------------- ADD DIALOG ----------------
  void _showAddDepartmentDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Add Department',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Department name',
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) return;

                await FirebaseFirestore.instance
                    .collection('departments')
                    .add({
                  'name': name,
                  'isActive': true,
                  'createdAt': Timestamp.now(),
                });

                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
