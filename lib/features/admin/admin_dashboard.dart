import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../widgets/logout_button.dart';

/// Admin home. Milestone 8 adds: user management, tutor verification
/// approvals, account suspension, reported listings, booking inspection.
///
/// Admin rights come from Firebase custom claims set server-side.
/// This screen is only reachable when the role is admin.
class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin panel'),
        actions: const [LogoutButton()],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Welcome, ${user?.displayName ?? 'admin'}.\n\nUser management and verifications come in Milestone 8.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
