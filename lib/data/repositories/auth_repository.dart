import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase/firebase_auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService);

  final FirebaseAuthService _authService;

  User? get currentUser => _authService.currentUser;
  Stream<User?> authStateChanges() => _authService.authStateChanges();

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _authService.signIn(email: email, password: password);
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _authService.register(email: email, password: password);
  }

  Future<void> forgotPassword(String email) {
    return _authService.sendResetPassword(email);
  }

  Future<void> logout() => _authService.signOut();
}
