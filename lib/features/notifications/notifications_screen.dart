import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/empty_state.dart';

/// In-app notifications (SRS FR-16): booking changes, messages,
/// verification updates, payment status. Created by Cloud Functions;
/// tapping one marks it read.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) {
      return const Scaffold(body: Center(child: Text('Please log in.')));
    }
    final notificationsAsync = ref.watch(notificationsProvider(me.uid));
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load notifications.\n$error',
        ),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              message:
                  'No notifications yet.\nBooking, message, and verification updates appear here.',
            );
          }
          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    switch (notification.type) {
                      'booking' => Icons.calendar_month,
                      'message' => Icons.chat_bubble_outline,
                      'verification' => Icons.verified_outlined,
                      'payment' => Icons.payments_outlined,
                      'call' => Icons.call_outlined,
                      _ => Icons.notifications_outlined,
                    },
                  ),
                  title: Text(
                    notification.title,
                    style: TextStyle(
                      fontWeight: notification.read
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(notification.body),
                  trailing: notification.read
                      ? null
                      : const Icon(Icons.circle, size: 10),
                  onTap: () => ref
                      .read(notificationRepositoryProvider)
                      .markRead(notification.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
