import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class AuthExceptionMessage implements Exception {
  final String message;
  const AuthExceptionMessage(this.message);

  @override
  String toString() => message;
}

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseAnalytics _analytics;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseAnalytics? analytics,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _analytics = analytics ?? FirebaseAnalytics.instance;

  User? get currentUser => _auth.currentUser;

  /// Register a new user with name, email, and password
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      await _analytics.logSignUp(signUpMethod: 'email_password');
    } on FirebaseAuthException catch (e) {
      throw AuthExceptionMessage(_mapFirebaseError(e));
    } catch (e, stack) {
      await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      throw const AuthExceptionMessage('An unexpected error occurred during registration.');
    }
  }

  /// Sign in with email and password
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _analytics.logLogin(loginMethod: 'email_password');
    } on FirebaseAuthException catch (e) {
      throw AuthExceptionMessage(_mapFirebaseError(e));
    } catch (e, stack) {
      await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      throw const AuthExceptionMessage('Failed to sign in. Please check your internet connection.');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      await _analytics.logEvent(name: 'password_reset_requested');
    } on FirebaseAuthException catch (e) {
      throw AuthExceptionMessage(_mapFirebaseError(e));
    } catch (e, stack) {
      await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      throw const AuthExceptionMessage('Failed to send password reset email.');
    }
  }

  /// Update profile photo URL
  Future<void> updatePhotoUrl(String photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthExceptionMessage('User is not authenticated.');
    }
    try {
      await user.updatePhotoURL(photoUrl.trim());
      await user.reload();
      await _analytics.logEvent(name: 'profile_photo_updated');
    } on FirebaseAuthException catch (e) {
      throw AuthExceptionMessage(_mapFirebaseError(e));
    }
  }

  /// Change password with re-authentication
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthExceptionMessage('User is not authenticated.');
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      await _analytics.logEvent(name: 'password_changed');
    } on FirebaseAuthException catch (e) {
      throw AuthExceptionMessage(_mapFirebaseError(e));
    } catch (e, stack) {
      await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      throw const AuthExceptionMessage('An error occurred while updating the password.');
    }
  }

  /// Sign out from account
  Future<void> signOut() async {
    await _analytics.logEvent(name: 'user_logout');
    await _auth.signOut();
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'requires-recent-login':
        return 'Please sign in again before changing your password.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Authentication error: ${e.message ?? e.code}';
    }
  }
}