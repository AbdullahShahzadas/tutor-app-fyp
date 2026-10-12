import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/models/app_user.dart';

void main() {
  group('parseUserRole', () {
    test('maps known role strings', () {
      expect(parseUserRole('student'), UserRole.student);
      expect(parseUserRole('tutor'), UserRole.tutor);
      expect(parseUserRole('admin'), UserRole.admin);
    });

    test('unknown or missing values safely default to student', () {
      expect(parseUserRole(null), UserRole.student);
      expect(parseUserRole(''), UserRole.student);
      expect(parseUserRole('superuser'), UserRole.student);
    });
  });

  group('AppUser.fromMap', () {
    test('reads email, name and role from Firestore data', () {
      final user = AppUser.fromMap('uid123', {
        'email': 'ali@example.com',
        'displayName': 'Ali',
        'role': 'tutor',
      });
      expect(user.uid, 'uid123');
      expect(user.email, 'ali@example.com');
      expect(user.displayName, 'Ali');
      expect(user.role, UserRole.tutor);
    });

    test('missing role defaults to student, never crashes', () {
      final user = AppUser.fromMap('uid123', {'email': 'a@b.c'});
      expect(user.role, UserRole.student);
    });
  });
}
