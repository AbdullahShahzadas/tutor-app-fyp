import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../providers/tutor_providers.dart';
import '../../widgets/logout_button.dart';
import '../../widgets/verification_badge.dart';
import '../booking/my_bookings_screen.dart';
import '../call/call_screen.dart';
import '../chat/chat_list_screen.dart';
import '../notifications/notifications_screen.dart';
import 'earnings_screen.dart';
import 'profile_setup_screen.dart';

/// Tutor home (SRS §9): verification status, profile, incoming
/// booking requests, messages, and earnings.
class TutorDashboard extends ConsumerWidget {
  const TutorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profileAsync =
        user == null ? null : ref.watch(tutorProfileProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor dashboard'),
        actions: const [LogoutButton()],
      ),
      body: Column(
        children: [
          const IncomingCallBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, ${user?.displayName ?? 'tutor'}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                profileAsync?.when(
                      loading: () => const Card(
                        child: ListTile(
                          leading: CircularProgressIndicator(),
                          title: Text('Loading your profile…'),
                        ),
                      ),
                      error: (error, _) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.error_outline),
                          title: Text('Could not load profile: $error'),
                        ),
                      ),
                      data: (profile) {
                        if (profile == null) {
                          return const Card(
                            child: ListTile(
                              leading: Icon(Icons.person_add_outlined),
                              title: Text('No profile yet'),
                              subtitle: Text(
                                  'Create your profile so students can find and book you.'),
                            ),
                          );
                        }
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.badge_outlined),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.displayName.isEmpty
                                        ? 'Your profile'
                                        : profile.displayName,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (profile.isVerified) ...[
                                  const SizedBox(width: 8),
                                  const VerificationBadge(),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              'Code @${profile.tutorCode} · '
                              'Verification: ${profile.verificationStatus} · '
                              '${profile.feeLabel}',
                            ),
                          ),
                        );
                      },
                    ) ??
                    const SizedBox.shrink(),
                const SizedBox(height: 8),
                _hubCard(
                  context,
                  icon: Icons.edit_outlined,
                  title: 'Edit my profile',
                  subtitle:
                      'Subjects, fees, availability, qualification documents',
                  screen: const ProfileSetupScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.calendar_month_outlined,
                  title: 'Booking requests',
                  subtitle: 'Accept or reject student requests',
                  screen: const MyBookingsScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.chat_bubble_outline,
                  title: 'Messages',
                  subtitle: 'Chat with your students',
                  screen: const ChatListScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.payments_outlined,
                  title: 'Earnings',
                  subtitle: 'Payments and platform commission',
                  screen: const EarningsScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Booking, message, and verification updates',
                  screen: const NotificationsScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hubCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget screen,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
      ),
    );
  }
}
