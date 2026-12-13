import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/doctor_model.dart';

class DoctorApprovalProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  List<DoctorModel> pendingDoctors = [];

  bool isLoadingAllDoctors = false;

List<DoctorModel> allDoctors = [];

  // 🔥 AUTO-FETCH ON PROVIDER CREATION
  DoctorApprovalProvider() {
    fetchPendingDoctors();
  }
  Future<void> fetchPendingDoctors() async {
  isLoading = true;
  notifyListeners();

  try {
    final snapshot = await _firestore
        .collection('doctors')
        .where('status', isEqualTo: 'pending')
        .get();

    pendingDoctors = snapshot.docs
        .map((doc) => DoctorModel.fromMap(doc.data(), doc.id))
        .toList();
  } catch (e) {
    debugPrint('❌ Error fetching pending doctors: $e');
    pendingDoctors = [];
  }

  isLoading = false;
  notifyListeners();
}



  Future<void> approveDoctor(String doctorId) async {
    await _firestore
        .collection('doctors')
        .doc(doctorId)
        .update({'status': 'approved'});

    pendingDoctors.removeWhere((d) => d.id == doctorId);
    notifyListeners();
  }

  Future<void> rejectDoctor(String doctorId) async {
    await _firestore
        .collection('doctors')
        .doc(doctorId)
        .update({'status': 'rejected'});

    pendingDoctors.removeWhere((d) => d.id == doctorId);
    notifyListeners();
  }



  Future<void> fetchAllDoctors() async {
  isLoadingAllDoctors = true;
  notifyListeners();

  try {
    final snapshot = await _firestore.collection('doctors').get();

    allDoctors = snapshot.docs
        .map((doc) => DoctorModel.fromMap(doc.data(), doc.id))
        .toList();
  } catch (e) {
    debugPrint('Error fetching all doctors: $e');
    allDoctors = [];
  }

  isLoadingAllDoctors = false;
  notifyListeners();
}
}
