import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../data/app_user.dart';
import '../data/auth_repository.dart';

enum AuthStatus { loading, signedOut, signedIn }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  AuthStatus _status = AuthStatus.loading;
  AppUser? _currentUser;
  String? _error;
  bool _isSigningIn = false;

  StreamSubscription<fb.User?>? _subscription;

  AuthStatus get status => _status;
  AppUser? get currentUser => _currentUser;
  String? get error => _error;
  bool get isSigningIn => _isSigningIn;
  bool get isManager => _currentUser?.isManager ?? false;

  AuthProvider() {
    _subscription = _repository.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(fb.User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }

    try {
      _currentUser = await _repository.currentAppUser();
      _status = AuthStatus.signedIn;
    } catch (e) {
      // Handles silent auth state check failures
      _currentUser = null;
      _status = AuthStatus.signedOut;
    }
    notifyListeners();
  }

  Future<bool> signIn(
    String email,
    String password, {
    required UserRole role,
  }) async {
    _isSigningIn = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _repository.signIn(
        email,
        password,
        selectedRole: role,
      );
      _status = AuthStatus.signedIn;
      _isSigningIn = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSigningIn = false;
      _error = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  String _friendlyError(Object e) {
    if (e is fb.FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        default:
          return e.message ?? 'Sign-in failed.';
      }
    }
    // Clean up Exception string formatting if thrown from custom checks
    return e.toString().replaceAll('Exception: ', '');
  }

  void clearError() => _error = null;

  Future<void> signOut() => _repository.signOut();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
