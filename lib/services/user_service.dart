
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Save user information
  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    required String role,
  }) async {
    if (role != 'customer' && role != 'provider') {
      throw Exception('Invalid user role');
    }

    await _firestore.collection('users').doc(uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get user information
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(
      String uid) async {
    return await _firestore
        .collection('users')
        .doc(uid)
        .get();
  }

  // Get the user's role
  Future<String?> getUserRole(String uid) async {
    DocumentSnapshot<Map<String, dynamic>> user =
    await _firestore.collection('users').doc(uid).get();

    if (!user.exists || user.data() == null) {
      return null;
    }

    return user.data()!['role'] as String?;
  }
}
