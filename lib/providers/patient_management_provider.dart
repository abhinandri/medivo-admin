
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PatientManagementProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String? error;

  List<Map<String, dynamic>> patients = [];

  // Fetch all registered patients
  Future<void> fetchPatients() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('users').get();

      patients = snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    } catch (e) {
      error = e.toString();
      debugPrint('Patient fetching error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Search patients by name or email
  List<Map<String, dynamic>> searchPatients(String query) {
    if (query.trim().isEmpty) {
      return patients;
    }

    final search = query.toLowerCase().trim();

    return patients.where((patient) {
      final name =
          (patient['name'] ?? '').toString().toLowerCase();

      final email =
          (patient['email'] ?? '').toString().toLowerCase();

      return name.contains(search) || email.contains(search);
    }).toList();
  }
}
