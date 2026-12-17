import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/empty_state.dart';

/// Tutor earnings (SRS FR-14, FR-15): payments received, platform
/// commission on first payments, and net amount.
class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) {
      return const Scaffold(body: Center(child: Text('Please log in.')));
    }
    final paymentsAsync = ref.watch(tutorPaymentsProvider(me.uid));
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: paymentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load earnings.\n$error',
        ),
        data: (payments) {
          if (payments.isEmpty) {
            return const EmptyState(
              icon: Icons.payments_outlined,
              message:
                  'No payments yet.\nCompleted bookings with recorded payments appear here.',
            );
          }
          final gross =
              payments.fold<double>(0, (sum, p) => sum + p.amount);
          final commission =
              payments.fold<double>(0, (sum, p) => sum + p.commissionAmount);
          final net = gross - commission;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total received: Rs ${net.round()}',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('Gross payments: Rs ${gross.round()}'),
                      Text(
                          'Platform commission (first payments): Rs ${commission.round()}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final payment in payments)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text('Rs ${payment.amount.round()}'),
                    subtitle: Text(
                      payment.isFirstPayment
                          ? 'First payment · commission Rs ${payment.commissionAmount.round()} · you receive Rs ${payment.tutorReceives.round()}'
                          : 'Repeat payment · no commission · you receive Rs ${payment.tutorReceives.round()}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
