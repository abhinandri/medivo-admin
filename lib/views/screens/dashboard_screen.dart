import 'package:admin_web/providers/admin_navigation_provider.dart';
import 'package:admin_web/providers/auth_provider.dart';
import 'package:admin_web/views/screens/appointment_management_screen.dart';
import 'package:admin_web/views/screens/doctor_management_screen.dart';
import 'package:admin_web/views/screens/patient_management_screen.dart';
import 'package:admin_web/views/screens/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dashboard_home.dart';
import 'pending_doctors.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {

    Future<void> _confirmLogout(BuildContext context) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      );
    },
  );

  if (shouldLogout != true || !context.mounted) return;

  try {
    await context.read<AuthProvider>().logout();
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logout failed: $e'),
      ),
    );
  }
}
    final nav = context.watch<AdminNavigationProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Row(
        children: [
          // ================= SIDEBAR =================
          Container(
            width: 240,
            color: const Color(0xFF1A1A1A),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Admin Panel',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                _sideBarItem(
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  selected: nav.currentPage == AdminPage.dashboard,
                  onTap: () {
                    nav.changePage(AdminPage.dashboard);
                  },
                ),

                // _sideBarItem(
                //   icon: Icons.medical_services,
                //   title: 'Doctors',
                //   selected: nav.currentPage == AdminPage.doctorsPending,
                //   onTap: () {
                //     nav.changePage(AdminPage.doctorsPending);
                //   },
                // ),
                _sideBarItem(
                  icon: Icons.people,
                  title: 'Patients',
                  selected: nav.currentPage == AdminPage.patients,
                  onTap: () {
                    nav.changePage(AdminPage.patients);
                  },
                ),
                _sideBarItem(
                  icon: Icons.medical_information,
                  title: 'Doctors',
                  selected: nav.currentPage == AdminPage.doctors,
                  onTap: () {
                    nav.changePage(AdminPage.doctors);
                  },
                ),
                _sideBarItem(
                  icon: Icons.calendar_month,
                  title: 'Appointments',
                  selected: nav.currentPage == AdminPage.appointments,
                  onTap: () {
                    nav.changePage(AdminPage.appointments);
                  },
                ),
                _sideBarItem(
                  icon: Icons.settings,
                  title: 'Settings',
                  selected: nav.currentPage == AdminPage.settings,
                  onTap: () {
                    nav.changePage(AdminPage.settings);
                  },
                ),
                const Spacer(),

              _sideBarItem(
                icon: Icons.logout,
                title: 'Logout',
                selected: false,
                onTap: () => _confirmLogout(context),
              ),
              const SizedBox(height: 20),
              ],
            ),
          ),

          // ================= MAIN CONTENT =================
          Expanded(
            child: Container(
              color: const Color(0xFF121212),
              child: KeyedSubtree(
                key: ValueKey(nav.currentPage),
                child: _buildContent(nav.currentPage),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CONTENT SWITCH =================
  Widget _buildContent(AdminPage page) {
    switch (page) {
      case AdminPage.dashboard:
        return const DashboardPage();

      case AdminPage.doctors:
        return const DoctorManagementScreen();

      case AdminPage.patients:
        return const PatientManagementScreen();

      case AdminPage.appointments:
        return const AppointmentManagementScreen();

      case AdminPage.settings:
        return const SettingsPage();
    }
  }

  // ================= SIDEBAR ITEM =================
  Widget _sideBarItem({
    required IconData icon,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2A2A2A) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.white : Colors.white70),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
