import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import 'app_user.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseService _service = FirebaseService.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AppUser> signIn(
    String email,
    String password, {
    required UserRole selectedRole,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    try {
      return await _getAndValidateUserDoc(
        credential.user!.uid,
        email,
        expectedRole: selectedRole,
      );
    } catch (e) {
      // Sign out immediately if role validation fails
      await _auth.signOut();
      rethrow;
    }
  }

  Future<AppUser?> currentAppUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _getAndValidateUserDoc(user.uid, user.email ?? '');
  }

  Future<AppUser> _getAndValidateUserDoc(
    String uid,
    String email, {
    UserRole? expectedRole,
  }) async {
    final existing = await _service.getDocument<AppUser>(
      path: FirestorePaths.users,
      id: uid,
      fromMap: AppUser.fromMap,
    );

    if (existing != null) {
      // STRICT ROLE VALIDATION:
      // If a specific role was expected (e.g. from the segmented button toggle),
      // make sure it matches their immutable role in Firestore.
      if (expectedRole != null && existing.role != expectedRole) {
        final expectedName = expectedRole == UserRole.manager
            ? 'Manager'
            : 'Employee';
        final actualName = existing.role == UserRole.manager
            ? 'Manager'
            : 'Employee';
        throw Exception(
          'Access denied. This account is registered as $actualName, not $expectedName.',
        );
      }
      return existing;
    }

    // If it's a completely new account, create their document with the selected role.
    final newUser = AppUser(
      uid: uid,
      email: email,
      role: expectedRole ?? UserRole.inspector,
    );
    await _service.setDocument(FirestorePaths.users, uid, newUser.toMap());
    return newUser;
  }

  Future<void> signOut() => _auth.signOut();
}
