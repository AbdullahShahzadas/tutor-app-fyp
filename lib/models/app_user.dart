/// User roles for the tutor marketplace.
///
/// The role is stored in Firestore AND mirrored in a Firebase custom claim.
/// Security rules and Cloud Functions trust the custom claim, never a
/// client-side field: users must not be able to grant themselves roles.
enum UserRole { student, tutor, admin }

/// Converts a stored role string to [UserRole].
/// Unknown or missing values safely default to [UserRole.student].
UserRole parseUserRole(String? raw) {
  return UserRole.values.firstWhere(
    (role) => role.name == raw,
    orElse: () => UserRole.student,
  );
}

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      role: parseUserRole(map['role'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role.name,
    };
  }
}
