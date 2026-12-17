import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().map(_userFromFirebase);
  }

  AppUser? get currentUser => _userFromFirebase(_auth.currentUser);

  AppUser? _userFromFirebase(User? user) {
    if (user == null) return null;
    final name = (user.displayName ?? '').trim();
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: name.isNotEmpty ? name : 'EcoSearch User',
    );
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Sign-in failed. Please try again.');
      }
      return _userFromFirebase(user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e.code));
    } catch (_) {
      throw const AuthException('Unable to sign in right now. Please try again.');
    }
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final trimmedName = name.trim();
      final trimmedEmail = email.trim();
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Account creation failed. Please try again.');
      }

      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }

      await _firestore.collection('users').doc(user.uid).set({
        'displayName': trimmedName.isNotEmpty ? trimmedName : 'EcoSearch User',
        'email': trimmedEmail,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return AppUser(
        uid: user.uid,
        email: trimmedEmail,
        displayName: trimmedName.isNotEmpty ? trimmedName : 'EcoSearch User',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e.code));
    } catch (_) {
      throw const AuthException('Unable to create account right now. Please try again.');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e.code));
    } catch (_) {
      throw const AuthException('Could not send reset email. Please try again.');
    }
  }

  Future<AppUser?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User canceled the Google sign-in picker.
        return null;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException('Google sign-in failed. Please try again.');
      }

      final displayName = (user.displayName ?? googleUser.displayName ?? '').trim();
      await _firestore.collection('users').doc(user.uid).set({
        'displayName': displayName.isNotEmpty ? displayName : 'EcoSearch User',
        'email': user.email ?? googleUser.email,
        'lastSignInAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return _userFromFirebase(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e.code));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'Google sign-in failed. Make sure Google Sign-In is enabled in Firebase Console.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore if user was not signed in with Google.
    }
    await _auth.signOut();
  }

  static String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'No account was found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
