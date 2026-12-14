
import 'package:firebase_auth/firebase_auth.dart';

import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final UserService _userService = UserService();

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Could not send password reset email');
    }
  }

  // Register a new user
  Future<User?> registerUser(
      String name,
      String email,
      String password,
      String role,
      ) async {
    try {
      // Normalize role.
      role = role.trim().toLowerCase();

      // Validate role.
      if (role != 'customer' && role != 'provider') {
        throw Exception('Invalid user role');
      }

      UserCredential result =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        await _userService.saveUserProfile(
          uid: user.uid,
          name: name,
          email: email,
          role: role,
        );
      }

      return user;

    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed');

    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Login an existing user
  Future<User?> loginUser(
      String email,
      String password,
      ) async {
    try {
      UserCredential result =
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      return result.user;

    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login failed');
    }
  }

  // Logout user
  Future<void> logout() async {
    await _auth.signOut();
  }
}