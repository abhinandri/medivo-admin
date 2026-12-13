import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Firebase admin login
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  User? get currentUser => _auth.currentUser;

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> changePassword(String newPassword) async {
  final user = _auth.currentUser;

  if (user == null) {
    throw Exception('No authenticated admin found');
  }

  await user.updatePassword(newPassword);
}
}
