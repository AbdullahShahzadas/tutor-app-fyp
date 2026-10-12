import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_user.dart';
import '../../providers/app_providers.dart';
import '../admin/admin_dashboard.dart';
import '../student/student_dashboard.dart';
import '../tutor/tutor_dashboard.dart';
import 'login_screen.dart';

/// Sends each signed-in user to the dashboard matching their role.
/// Not signed in -> login screen. Role comes from [currentUserProvider],
/// which is set by the auth service (backed by Firestore + custom claims).
class RoleGate extends ConsumerWidget {
  const RoleGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const LoginScreen();
    }
    return switch (user.role) {
      UserRole.student => const StudentDashboard(),
      UserRole.tutor => const TutorDashboard(),
      UserRole.admin => const AdminDashboard(),
    };
  }
}
