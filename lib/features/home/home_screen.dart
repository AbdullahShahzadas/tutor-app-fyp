import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_button.dart';

/// Placeholder home screen.
/// Milestone 5+ replaces this with role-based navigation:
/// student dashboard, tutor dashboard, admin panel.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appName = ref.watch(appNameProvider);
    return Scaffold(
      appBar: AppBar(title: Text(appName)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school, size: 72),
              const SizedBox(height: 16),
              Text(
                'Find a tutor. Book a lesson.',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Get started',
                onPressed: () {
                  // TODO(Milestone 5): route to auth / role dashboards.
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
