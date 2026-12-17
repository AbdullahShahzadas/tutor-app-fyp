import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tutor_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../providers/tutor_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/verification_badge.dart';
import '../booking/booking_screen.dart';
import '../call/call_screen.dart';
import '../chat/chat_screen.dart';

/// Full tutor profile (SRS FR-07): portfolio, subjects, experience,
/// qualification-verification status, fee options, availability,
/// reviews, and contact actions (message / call / book / report).
class TutorDetailScreen extends ConsumerWidget {
  final String tutorId;

  const TutorDetailScreen({super.key, required this.tutorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tutorAsync = ref.watch(tutorProfileProvider(tutorId));
    return Scaffold(
      appBar: AppBar(title: const Text('Tutor profile')),
      body: tutorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load this tutor.\n$error',
        ),
        data: (tutor) {
          if (tutor == null) {
            return const EmptyState(
              icon: Icons.person_off_outlined,
              message: 'This tutor profile no longer exists.',
            );
          }
          return _TutorDetailBody(tutor: tutor);
        },
      ),
    );
  }
}

class _TutorDetailBody extends ConsumerWidget {
  final TutorProfile tutor;

  const _TutorDetailBody({required this.tutor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final reviewsAsync = ref.watch(tutorReviewsProvider(tutor.userId));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(
                tutor.displayName.isEmpty
                    ? '?'
                    : tutor.displayName[0].toUpperCase(),
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tutor.displayName.isEmpty ? 'Tutor' : tutor.displayName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (tutor.tutorCode.isNotEmpty)
                    Text('@${tutor.tutorCode}',
                        style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  if (tutor.isVerified)
                    const VerificationBadge()
                  else
                    Text(
                      'Verification: ${tutor.verificationStatus}',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (tutor.bio.isNotEmpty) Text(tutor.bio),
        const SizedBox(height: 16),
        _infoRow(Icons.menu_book, 'Subjects', tutor.subjects.join(', ')),
        _infoRow(Icons.payments_outlined, 'Fee', tutor.feeLabel),
        _infoRow(Icons.work_outline, 'Experience',
            '${tutor.experienceYears} years'),
        if (tutor.city.isNotEmpty)
          _infoRow(Icons.place_outlined, 'City', tutor.city),
        _infoRow(Icons.cast_for_education, 'Teaching mode', tutor.modeLabel),
        if (tutor.availability.isNotEmpty)
          _infoRow(Icons.schedule, 'Availability', tutor.availability),
        if (tutor.ratingCount > 0)
          _infoRow(
            Icons.star_outline,
            'Rating',
            '${tutor.ratingAverage.toStringAsFixed(1)} '
                'from ${tutor.ratingCount} review(s)',
          ),
        if (tutor.qualifications.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Qualifications', style: theme.textTheme.titleMedium),
          for (final q in tutor.qualifications)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.school_outlined),
              title: Text(q['title'] ?? ''),
              subtitle: Text(
                '${q['institution'] ?? ''}'
                '${(q['year'] ?? '').isNotEmpty ? ' (${q['year']})' : ''}',
              ),
            ),
        ],
        const SizedBox(height: 24),
        if (me != null && me.uid != tutor.userId) ...[
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Book'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingScreen(tutor: tutor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Message'),
                  onPressed: () async {
                    final conversationId = await ref
                        .read(chatRepositoryProvider)
                        .openConversation(
                          studentId: me.uid,
                          studentName: me.displayName,
                          tutorId: tutor.userId,
                          tutorName: tutor.displayName,
                        );
                    if (!context.mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          conversationId: conversationId,
                          otherName: tutor.displayName,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Call'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OutgoingCallScreen(tutor: tutor),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Report this tutor'),
            onPressed: () => _showReportDialog(context, ref),
          ),
        ],
        const SizedBox(height: 24),
        Text('Reviews', style: theme.textTheme.titleMedium),
        reviewsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Could not load reviews: $error'),
          data: (reviews) {
            if (reviews.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No reviews yet.'),
              );
            }
            return Column(
              children: [
                for (final review in reviews)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      child: Text(review.studentName.isEmpty
                          ? '?'
                          : review.studentName[0].toUpperCase()),
                    ),
                    title: Text(
                      '${'★' * review.rating}${'☆' * (5 - review.rating)} '
                      '· ${review.studentName}',
                    ),
                    subtitle: Text(review.comment),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _showReportDialog(BuildContext context, WidgetRef ref) async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report this tutor'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'What happened?',
            hintText: 'Describe the suspicious or inappropriate behaviour.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send report'),
          ),
        ],
      ),
    );
    if (submitted != true || controller.text.trim().isEmpty) return;
    await ref.read(reportRepositoryProvider).fileReport(
          reporterId: me.uid,
          reportedUserId: tutor.userId,
          reportedName: tutor.displayName,
          reason: controller.text.trim(),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report sent. An admin will review it.'),
        ),
      );
    }
  }
}
