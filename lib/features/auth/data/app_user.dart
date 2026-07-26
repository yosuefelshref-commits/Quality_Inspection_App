enum UserRole { manager, inspector }

class AppUser {
  final String uid;
  final String email;
  final UserRole role;

  const AppUser({required this.uid, required this.email, required this.role});

  bool get isManager => role == UserRole.manager;

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      email: map['email'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.inspector,
      ),
    );
  }

  Map<String, dynamic> toMap() => {'email': email, 'role': role.name};
}
