
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Register new user
  Future<User?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user!.updateDisplayName(name.trim());

    await result.user!.sendEmailVerification();

    return result.user;
  }

  // Login user
  Future<User?> loginUser({
    required String email,
    required String password,
  }) async {
    UserCredential result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user!.reload();

    User? user = _auth.currentUser;

    if (user != null && !user.emailVerified) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Please verify your email first.',
      );
    }

    return user;
  }

  // Send password reset email
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // Check current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Logout
  Future<void> logoutUser() async {
    await _auth.signOut();
  }

  // Check email verification
  Future<bool> isEmailVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }
}
