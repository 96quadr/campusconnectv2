import 'package:firebase_auth/firebase_auth.dart';

class SafeAuthHandler {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Safely create user with email and password
  /// Handles Pigeon type cast error that occurs even when registration succeeds
  static Future<User?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Attempt normal registration
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;

    } catch (e) {
      // Check if this is the Pigeon type cast error
      if (_isPigeonTypeCastError(e)) {
        print('Pigeon type cast error detected - verifying if user was created...');

        // Wait for Firebase to sync
        await Future.delayed(const Duration(milliseconds: 800));

        // Force refresh and check current user
        await _auth.currentUser?.reload();
        final currentUser = _auth.currentUser;

        // Verify the user matches what we tried to create
        if (currentUser != null && currentUser.email == email) {
          print('User was successfully created despite Pigeon error');
          return currentUser;
        }

        // If no user found, the error was real
        print('No user found after Pigeon error - rethrowing');
      }

      // Re-throw if not a Pigeon error or if user wasn't created
      rethrow;
    }
  }

  /// Safely sign in with email and password
  static Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;

    } catch (e) {
      if (_isPigeonTypeCastError(e)) {
        print('Pigeon type cast error detected - verifying login...');

        await Future.delayed(const Duration(milliseconds: 800));
        await _auth.currentUser?.reload();
        final currentUser = _auth.currentUser;

        if (currentUser != null && currentUser.email == email) {
          print('Login succeeded despite Pigeon error');
          return currentUser;
        }
      }
      rethrow;
    }
  }

  /// Check if error is the specific Pigeon type cast error
  static bool _isPigeonTypeCastError(dynamic error) {
    final errorString = error.toString();
    return errorString.contains('PigeonUserDetails') ||
        errorString.contains('List<Object?>') ||
        errorString.contains('is not a subtype of type') &&
            errorString.contains('in type cast');
  }
}