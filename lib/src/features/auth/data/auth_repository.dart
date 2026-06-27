import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../domain/app_user.dart';

class AuthRepository {
  AuthRepository({required SecureStore secureStore})
    : _secureStore = secureStore;

  final SecureStore _secureStore;

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  AppUser? get currentUser {
    if (_firebaseReady && FirebaseAuth.instance.currentUser != null) {
      return _fromFirebase(FirebaseAuth.instance.currentUser!);
    }
    return null;
  }

  Stream<AppUser?> authStateChanges() {
    if (_firebaseReady) {
      return FirebaseAuth.instance.authStateChanges().map(
        (user) => user == null ? null : _fromFirebase(user),
      );
    }
    return Stream<AppUser?>.value(null);
  }

  Future<AppUser> login(String email, String password) async {
    _validate(email, password);
    if (!_firebaseReady) return _demoUser(email);
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _fromFirebase(credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_firebaseMessage(error), cause: error);
    }
  }

  Future<AppUser> register(String email, String password, String name) async {
    _validate(email, password);
    if (!_firebaseReady) return _demoUser(email, name: name);
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      await credential.user?.updateDisplayName(name);
      return _fromFirebase(credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_firebaseMessage(error), cause: error);
    }
  }

  Future<AppUser> signInWithGoogle() async {
    if (!_firebaseReady)
      return _demoUser('reader@bookverse.app', name: 'BookVerse Reader');
    try {
      final provider = GoogleAuthProvider()..addScope('email');
      final credential = await FirebaseAuth.instance.signInWithProvider(
        provider,
      );
      return _fromFirebase(credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_firebaseMessage(error), cause: error);
    } catch (error) {
      throw AuthException(
        'Google Sign-In is not available on this platform yet.',
        cause: error,
      );
    }
  }

  Future<void> forgotPassword(String email) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      throw const AuthException('Enter a valid email address.');
    }
    if (!_firebaseReady) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthException(_firebaseMessage(error), cause: error);
    }
  }

  Future<void> logout() async {
    await _secureStore.delete(key: 'demoUser');
    if (_firebaseReady) await FirebaseAuth.instance.signOut();
  }

  void _validate(String email, String password) {
    if (email.trim().isEmpty || !email.contains('@')) {
      throw const AuthException('Enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
  }

  Future<AppUser> _demoUser(String email, {String? name}) async {
    final user = AppUser(
      id: 'demo-${email.hashCode}',
      email: email.trim(),
      name: name?.trim().isNotEmpty == true
          ? name!.trim()
          : email.split('@').first,
      isDemo: true,
    );
    await _secureStore.write(key: 'demoUser', value: user.email);
    return user;
  }

  AppUser _fromFirebase(User user) {
    return AppUser(
      id: user.uid,
      email: user.email ?? 'reader@bookverse.app',
      name: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!
          : 'BookVerse Reader',
      photoUrl: user.photoURL,
    );
  }

  String _firebaseMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'user-not-found' => 'No account exists for that email.',
      'wrong-password' => 'The password is incorrect.',
      'email-already-in-use' => 'That email is already registered.',
      'weak-password' => 'Choose a stronger password.',
      'network-request-failed' => 'Check your connection and try again.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}
