import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DashboardStatisticsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String? error;

  int totalPatients = 0;
  int totalDoctors = 0;
  int pendingDoctors = 0;
  int totalAppointments = 0;

  Future<void> fetchStatistics() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _firestore.collection('users').get(),
        _firestore
            .collection('doctors')
            .where('status', isEqualTo: 'approved')
            .get(),
        _firestore
            .collection('doctors')
            .where('status', isEqualTo: 'pending')
            .get(),
        _firestore.collection('appointments').get(),
      ]);

      totalPatients = results[0].docs.length;
      totalDoctors = results[1].docs.length;
      pendingDoctors = results[2].docs.length;
      totalAppointments = results[3].docs.length;
    } catch (e) {
      error = e.toString();
      debugPrint('Dashboard statistics error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}