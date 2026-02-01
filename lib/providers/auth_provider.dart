import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? _user;
  String? _userRole;
  bool _loading = true;

  User? get user => _user;
  String? get userRole => _userRole;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initAuth();
  }

  void _initAuth() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        await _fetchUserRole(user.uid);
      } else {
        _userRole = null;
      }
      _loading = false;
      notifyListeners();
    });
  }

  Future<void> _fetchUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userRole = doc['role'] ?? 'Family Member';
        print('✅ Role fetched from Firestore: $_userRole');
      } else {
        print('⚠️ User document does not exist in Firestore, using default role');
        _userRole = 'Family Member';
      }
    } catch (e) {
      print('⚠️ Could not fetch user role from Firestore: $e');
      // Set default role on error - do NOT throw
      _userRole = 'Family Member';
      print('⚠️ Using default role: $_userRole');
    }
  }

  Future<void> signup(String email, String password, String role) async {
    try {
      try {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        // This handles Firebase SDK type casting errors
        if (!e.toString().contains('PigeonUserDetails')) {
          // Real Firebase auth error - rethrow
          rethrow;
        }
        // Otherwise, ignore the SDK error and continue
        print('⚠️ Firebase SDK type error (ignoring): $e');
      }

      // Small delay to let Firebase finish processing
      await Future.delayed(Duration(milliseconds: 100));

      // Get user from auth instance to avoid type casting issues
      final user = _auth.currentUser;
      if (user == null) {
        throw 'Signup failed. Please try again.';
      }

      print('✅ User created in Firebase Auth: ${user.email}');

      // Try to store user data in Firestore with error handling
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
          'displayName': '',
        });
        print('✅ User data saved to Firestore');
      } catch (firestoreError) {
        print('⚠️ Warning: Could not save to Firestore: $firestoreError');
        print('⚠️ User is authenticated but role not saved. Retrying...');
        
        // Retry once more
        await Future.delayed(Duration(seconds: 1));
        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
          'displayName': '',
        });
        print('✅ User data saved to Firestore on retry');
      }

      _user = user;
      _userRole = role;
      _loading = false;
      notifyListeners();
      
      print('✅ Signup successful: ${user.email}');
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String errorMsg;
      switch (e.code) {
        case 'email-already-in-use':
          errorMsg = 'This email is already registered. Please login instead.';
          break;
        case 'weak-password':
          errorMsg = 'Password is too weak. Use at least 6 characters.';
          break;
        case 'invalid-email':
          errorMsg = 'Invalid email format. Please check and try again.';
          break;
        default:
          errorMsg = e.message ?? 'Signup failed. Please try again.';
      }
      throw errorMsg;
    } catch (e) {
      print('❌ Signup error: $e');
      throw 'Signup failed: $e';
    }
  }

  Future<void> login(String email, String password) async {
    try {
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        // This handles Firebase SDK type casting errors
        if (!e.toString().contains('PigeonUserDetails')) {
          // Real Firebase auth error - rethrow
          rethrow;
        }
        // Otherwise, ignore the SDK error and continue
        print('⚠️ Firebase SDK type error (ignoring): $e');
      }
        
      // Small delay to let Firebase finish processing
      await Future.delayed(Duration(milliseconds: 100));
        
      // Get user from auth instance to avoid type casting issues
      final user = _auth.currentUser;
      if (user == null) {
        throw 'Login failed. Please try again.';
      }

      print('✅ User authenticated: ${user.email}');

      _user = user;
      
      // Try to fetch user role (won't throw error, just uses default)
      await _fetchUserRole(user.uid);
      
      _loading = false;
      notifyListeners();
      
      print('✅ Login successful: ${user.email} with role $_userRole');
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String errorMsg;
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
          errorMsg = 'Incorrect password. Use "Forgot Password?" to reset it.';
          break;
        case 'user-not-found':
          errorMsg = 'No account found with this email. Please sign up first.';
          break;
        case 'invalid-email':
          errorMsg = 'Invalid email format. Please check and try again.';
          break;
        case 'user-disabled':
          errorMsg = 'This account has been disabled. Contact support.';
          break;
        case 'too-many-requests':
          errorMsg = 'Too many failed attempts. Try again later or reset password.';
          break;
        default:
          errorMsg = e.message ?? 'Login failed. Please check your credentials.';
      }
      throw errorMsg;
    } catch (e) {
      print('❌ Login error: $e');
      throw 'Login failed: $e';
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
      _user = null;
      _userRole = null;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signInWithGoogle({String role = 'Family Member'}) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw 'Google sign-in cancelled';
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      
      // Get user from auth instance to avoid type casting issues
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Google sign-in succeeded but no user found');
      }

      // Check if user exists in Firestore
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) {
        // Create new user document for Google sign-in
        await _firestore.collection('users').doc(user.uid).set({
          'email': user.email ?? '',
          'role': role,
          'displayName': user.displayName ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      _user = user;
      await _fetchUserRole(user.uid);
      _loading = false;
      notifyListeners();
      
      print('✅ Google sign-in successful: ${user.email}');
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      throw e.message ?? 'Google sign-in failed. Please try again.';
    } catch (e) {
      print('❌ Google sign-in error: $e');
      if (e.toString().contains('cancelled')) {
        throw 'Google sign-in was cancelled';
      }
      throw 'Google sign-in failed. Please try again.';
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      print('✅ Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String errorMsg;
      switch (e.code) {
        case 'user-not-found':
          errorMsg = 'No account found with this email.';
          break;
        case 'invalid-email':
          errorMsg = 'Invalid email format.';
          break;
        default:
          errorMsg = e.message ?? 'Failed to send reset email.';
      }
      throw errorMsg;
    } catch (e) {
      print('❌ Password reset error: $e');
      throw 'Failed to send reset email. Please try again.';
    }
  }
}
