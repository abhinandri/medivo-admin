
import 'package:admin_web/core/constants/admin_constants.dart';
import 'package:admin_web/providers/admin_navigation_provider.dart';
import 'package:admin_web/providers/appointment_management_provider.dart';
import 'package:admin_web/providers/auth_provider.dart';
import 'package:admin_web/providers/dashboard_statistics_provider.dart';
import 'package:admin_web/providers/doctor_approval_provider.dart';
import 'package:admin_web/providers/patient_management_provider.dart';
import 'package:admin_web/views/screens/dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'views/screens/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DoctorApprovalProvider()),
        ChangeNotifierProvider(create: (_) => AdminNavigationProvider()),
        ChangeNotifierProvider(create: (_) => DashboardStatisticsProvider()),
        ChangeNotifierProvider(create: (_) => PatientManagementProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentManagementProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(),
    );
  }
}

// ================= AUTHENTICATION GATE =================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF121212),
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFF121212),
            body: Center(
              child: Text(
                'Authentication error: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final user = snapshot.data;

        // No authenticated user: show login.
        if (user == null) {
          return const LoginView();
        }

        // Check whether the authenticated user is an authorized admin.
        final isAdmin = adminEmails.any(
          (email) =>
              email.trim().toLowerCase() ==
              (user.email ?? '').trim().toLowerCase(),
        );

        if (isAdmin) {
          return const DashboardScreen();
        }

        return const UnauthorizedAdminView();
      },
    );
  }
}

// ================= UNAUTHORIZED USER =================

class UnauthorizedAdminView extends StatelessWidget {
  const UnauthorizedAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'You are not authorized to access the Admin Panel.',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
