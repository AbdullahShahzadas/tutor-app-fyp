import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../providers/app_providers.dart';
import '../../widgets/logout_button.dart';
import '../assistant/assistant_screen.dart';
import '../booking/my_bookings_screen.dart';
import '../call/call_screen.dart';
import '../chat/chat_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../search/tutor_search_screen.dart';
import 'student_profile_screen.dart';

/// Student home (SRS §9): search entry, subject categories,
/// AI assistant entry point, and links to bookings/messages.
class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor Finder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'My learning profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentProfileScreen(),
              ),
            ),
          ),
          const LogoutButton(),
        ],
      ),
      body: Column(
        children: [
          const IncomingCallBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, ${user?.displayName ?? 'student'}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                const Text(
                    'Find a verified tutor by subject, city, and budget.'),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.search),
                    title: const Text('Search tutors'),
                    subtitle:
                        const Text('Subject, city, mode, and fee filters'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TutorSearchScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Subjects',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.subjects
                      .map(
                        (subject) => ActionChip(
                          label: Text(subject),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TutorSearchScreen(),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                _hubCard(
                  context,
                  icon: Icons.smart_toy_outlined,
                  title: 'AI Assistant',
                  subtitle:
                      'Ask for tutors by subject and budget, or type @TutorID',
                  screen: const AssistantScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.calendar_month_outlined,
                  title: 'My bookings',
                  subtitle: 'Requests, payments, and reviews',
                  screen: const MyBookingsScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.chat_bubble_outline,
                  title: 'Messages',
                  subtitle: 'Chat directly with your tutors',
                  screen: const ChatListScreen(),
                ),
                _hubCard(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Booking, message, and payment updates',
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
