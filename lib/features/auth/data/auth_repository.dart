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
    UserRole role = UserRole.inspector,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchOrCreateUserDoc(credential.user!.uid, email, role: role);
  }

  Future<AppUser?> currentAppUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchOrCreateUserDoc(user.uid, user.email ?? '');
  }

  Future<AppUser> _fetchOrCreateUserDoc(
    String uid,
    String email, {
    UserRole? role,
  }) async {
    final existing = await _service.getDocument<AppUser>(
      path: FirestorePaths.users,
      id: uid,
      fromMap: AppUser.fromMap,
    );
    if (existing != null) {
      if (role != null && existing.role != role) {
        final updatedUser = AppUser(uid: uid, email: email, role: role);
        await _service.setDocument(FirestorePaths.users, uid, updatedUser.toMap());
        return updatedUser;
      }
      return existing;
    }

    final newUser = AppUser(
      uid: uid,
      email: email,
      role: role ?? UserRole.inspector,
    );
    await _service.setDocument(FirestorePaths.users, uid, newUser.toMap());
    return newUser;
  }

  Future<void> signOut() => _auth.signOut();
}
