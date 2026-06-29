import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/error.dart';

// Repository
abstract class AuthRepository {
  Stream<AuthState> get authStateChanges;
  Future<void> signUpEmail(String email, String password);
  Future<void> signInEmail(String email, String password);
  Future<void> signInGoogle();
  Future<void> signOut();
  String? getCurrentUID();
}

class AuthRepositoryImpl implements AuthRepository {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  Stream<AuthState> get authStateChanges {
    return _auth.authStateChanges().map((user) => user != null
        ? AuthState.authenticated(user.uid)
        : const AuthState.unauthenticated());
  }

  @override
  Future<void> signUpEmail(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Sign up failed');
    }
  }

  @override
  Future<void> signInEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Sign in failed');
    }
  }

  @override
  Future<void> signInGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw AuthFailure('Google sign-in cancelled');

      final googleAuth = await googleUser.authentication;
      final cred = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(cred);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  @override
  String? getCurrentUID() => _auth.currentUser?.uid;
}

// State
class AuthState {
  final bool isAuthenticated;
  final String? uid;

  const AuthState({required this.isAuthenticated, this.uid});
  const AuthState.authenticated(this.uid) : isAuthenticated = true;
  const AuthState.unauthenticated()
      : isAuthenticated = false,
        uid = null;
}

// Providers
final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepositoryImpl());

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
