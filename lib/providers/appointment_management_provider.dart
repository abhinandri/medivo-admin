
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AppointmentManagementProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String? error;

  List<Map<String, dynamic>> appointments = [];

  
Future<void> fetchAppointments() async {
  isLoading = true;
  error = null;
  notifyListeners();

  try {
    final results = await Future.wait([
      _firestore.collection('appointments').get(),
      _firestore.collection('users').get(),
    ]);

    final appointmentSnapshot =
        results[0] as QuerySnapshot<Map<String, dynamic>>;

    final patientSnapshot =
        results[1] as QuerySnapshot<Map<String, dynamic>>;

    // Create a patient lookup map using document IDs.
    final Map<String, Map<String, dynamic>> patientMap = {
      for (final doc in patientSnapshot.docs)
        doc.id: doc.data(),
    };

    appointments = appointmentSnapshot.docs.map((doc) {
      final data = doc.data();

      final userId = data['userId']?.toString() ?? '';
      final patient = patientMap[userId];

      return {
        'id': doc.id,
        ...data,
        'patientName': patient?['name'] ?? 'Unknown Patient',
        'patientEmail': patient?['email'] ?? 'N/A',
        'patientPhoto': patient?['photoUrl'] ?? '',
      };
    }).toList();

    // Latest appointments first.
    appointments.sort((a, b) {
      final aDate = a['createdAt'] as Timestamp?;
      final bDate = b['createdAt'] as Timestamp?;

      return (bDate?.compareTo(aDate ?? Timestamp(0, 0)) ?? 0);
    });
  } catch (e) {
    error = e.toString();
    debugPrint('Appointment fetching error: $e');
  } finally {
    isLoading = false;
    notifyListeners();
  }
}


  List<Map<String, dynamic>> searchAppointments(String query) {
    if (query.trim().isEmpty) return appointments;

    final search = query.toLowerCase().trim();

    return appointments.where((appointment) {
      final doctorName =
          (appointment['doctorName'] ?? '').toString().toLowerCase();

      final specialization =
          (appointment['specialization'] ?? '').toString().toLowerCase();

      final bookingId =
          (appointment['bookingId'] ?? '').toString().toLowerCase();

      return doctorName.contains(search) ||
          specialization.contains(search) ||
          bookingId.contains(search);
    }).toList();
  }
}
