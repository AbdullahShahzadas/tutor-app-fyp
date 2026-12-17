import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_user.dart';
import '../../models/booking.dart';
import '../../models/review.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/empty_state.dart';

/// Bookings list for both roles (SRS FR-13).
/// Tutor: accept/reject pending requests, mark lessons completed.
/// Student: cancel, record payment, review after completion.
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) {
      return const Scaffold(body: Center(child: Text('Please log in.')));
    }
    final isTutor = me.role == UserRole.tutor;
    final bookingsAsync = isTutor
        ? ref.watch(tutorBookingsProvider(me.uid))
        : ref.watch(studentBookingsProvider(me.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load bookings.\n$error',
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return EmptyState(
              icon: Icons.calendar_month_outlined,
              message: isTutor
                  ? 'No booking requests yet.\nStudents will appear here when they book you.'
                  : 'No bookings yet.\nFind a tutor and send a booking request.',
            );
          }
          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) => _BookingCard(
              booking: bookings[index],
              isTutor: isTutor,
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final Booking booking;
  final bool isTutor;

  const _BookingCard({required this.booking, required this.isTutor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final otherName = isTutor ? booking.studentName : booking.tutorName;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${booking.subject} with $otherName',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(booking.status.name),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Topic: ${booking.topic}'),
            Text('Fee: Rs ${booking.price.round()} (${booking.feeType})'),
            if (booking.dateTime != null)
              Text('When: ${booking.dateTime.toString().substring(0, 16)}'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _actions(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, WidgetRef ref) {
    final repo = ref.read(bookingRepositoryProvider);
    final actions = <Widget>[];

    if (isTutor && booking.status == BookingStatus.pending) {
      actions.addAll([
        FilledButton(
          onPressed: () => repo.tutorDecision(booking.id, accept: true),
          child: const Text('Accept'),
        ),
        OutlinedButton(
          onPressed: () => repo.tutorDecision(booking.id, accept: false),
          child: const Text('Reject'),
        ),
      ]);
    }
    if (isTutor && booking.status == BookingStatus.accepted) {
      actions.add(
        FilledButton(
          onPressed: () => repo.completeBooking(booking.id),
          child: const Text('Mark lesson completed'),
        ),
      );
    }
    if (!isTutor &&
        (booking.status == BookingStatus.pending ||
            booking.status == BookingStatus.accepted)) {
      actions.add(
        OutlinedButton(
          onPressed: () => repo.cancelBooking(booking.id),
          child: const Text('Cancel booking'),
        ),
      );
    }
    if (!isTutor && booking.status == BookingStatus.accepted) {
      actions.add(
        FilledButton(
          onPressed: () => _recordPayment(context, ref),
          child: const Text('Record payment'),
        ),
      );
    }
    if (!isTutor && booking.status == BookingStatus.completed) {
      actions.add(
        FilledButton(
          onPressed: () => _showReviewDialog(context, ref),
          child: const Text('Review tutor'),
        ),
      );
    }
    return actions;
  }

  Future<void> _recordPayment(BuildContext context, WidgetRef ref) async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    try {
      final payment = await ref.read(paymentRepositoryProvider).recordPayment(
            bookingId: booking.id,
            studentId: me.uid,
            tutorId: booking.tutorId,
            amount: booking.price,
          );
      if (!context.mounted) return;
      final message = payment.isFirstPayment
          ? 'Payment recorded. First payment with this tutor: '
              'platform commission Rs ${payment.commissionAmount.round()}, '
              'tutor receives Rs ${payment.tutorReceives.round()}.'
          : 'Payment recorded. No commission on repeat payments.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not record payment: $error')),
        );
      }
    }
  }

  Future<void> _showReviewDialog(BuildContext context, WidgetRef ref) async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    var rating = 5;
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Review ${booking.tutorName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var star = 1; star <= 5; star++)
                    IconButton(
                      icon: Icon(
                        star <= rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () => setState(() => rating = star),
                    ),
                ],
              ),
              TextField(
                controller: controller,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Comment (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Send review'),
            ),
          ],
        ),
      ),
    );
    if (submitted != true) return;
    await ref.read(reviewRepositoryProvider).addReview(
          Review(
            id: booking.id,
            bookingId: booking.id,
            studentId: me.uid,
            studentName: me.displayName,
            tutorId: booking.tutorId,
            rating: rating,
            comment: controller.text.trim(),
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for your review!')),
      );
    }
  }
}
