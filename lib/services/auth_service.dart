import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Safely register with email and password
  /// Handles Pigeon type cast error that occurs even when registration succeeds
  Future<UserModel?> register({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String mail,
    required String department,
    required String level,
  }) async {
    try {
      // Use safe creation method to handle Pigeon type cast error
      final user = await _safeCreateUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        // Update display name
        await user.updateDisplayName(fullName);

        UserModel newUser = UserModel(
          uid: user.uid,
          email: email,
          fullName: fullName,
          studentId: studentId,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
        return newUser;
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
    return null;
  }

  /// Safely login with email and password
  /// Handles Pigeon type cast error that occurs even when login succeeds
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      // Use safe sign in method to handle Pigeon type cast error
      final user = await _safeSignInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          return UserModel.fromFirestore(doc);
        }
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login failed');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
    return null;
  }

  /// Safe wrapper for createUserWithEmailAndPassword
  /// Catches Pigeon type cast error and verifies if user was actually created
  Future<User?> _safeCreateUserWithEmailAndPassword({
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
        print('Pigeon type cast error detected in register - verifying...');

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

        print('No user found after Pigeon error - registration actually failed');
      }

      // Re-throw if not a Pigeon error or if user wasn't created
      rethrow;
    }
  }

  /// Safe wrapper for signInWithEmailAndPassword
  /// Catches Pigeon type cast error and verifies if user was actually logged in
  Future<User?> _safeSignInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Attempt normal login
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;

    } catch (e) {
      // Check if this is the Pigeon type cast error
      if (_isPigeonTypeCastError(e)) {
        print('Pigeon type cast error detected in login - verifying...');

        // Wait for Firebase to sync
        await Future.delayed(const Duration(milliseconds: 800));

        // Force refresh and check current user
        await _auth.currentUser?.reload();
        final currentUser = _auth.currentUser;

        // Verify the user matches what we tried to login
        if (currentUser != null && currentUser.email == email) {
          print('Login succeeded despite Pigeon error');
          return currentUser;
        }

        print('No user found after Pigeon error - login actually failed');
      }

      // Re-throw if not a Pigeon error or if user wasn't logged in
      rethrow;
    }
  }

  /// Check if error is the specific Pigeon type cast error
  bool _isPigeonTypeCastError(dynamic error) {
    final errorString = error.toString();
    return errorString.contains('PigeonUserDetails') ||
        errorString.contains('List<Object?>') ||
        (errorString.contains('is not a subtype of type') &&
            errorString.contains('in type cast'));
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error getting user data: $e');
    }
    return null;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}