import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/feature_providers.dart';
import '../../providers/tutor_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/logout_button.dart';

/// Admin panel (SRS FR-18): tutor verification queue (FR-05),
/// user reports (FR-17), and commission oversight (FR-15).
///
/// Admin rights come from Firebase custom claims set server-side.
/// This screen is only reachable when the role is admin, and
/// firestore.rules enforce every action again on the server.
class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin panel'),
          actions: const [LogoutButton()],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.verified_outlined), text: 'Verification'),
              Tab(icon: Icon(Icons.flag_outlined), text: 'Reports'),
              Tab(icon: Icon(Icons.payments_outlined), text: 'Commission'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _VerificationTab(),
            _ReportsTab(),
            _CommissionTab(),
          ],
        ),
      ),
    );
  }
}

/// Tutors waiting for a document decision (FR-05).
class _VerificationTab extends ConsumerWidget {
  const _VerificationTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingVerificationProvider);
    return pendingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load the queue.\n$error',
      ),
      data: (tutors) {
        if (tutors.isEmpty) {
          return const EmptyState(
            icon: Icons.verified_outlined,
            message: 'No tutors waiting for verification.',
          );
        }
        return ListView.builder(
          itemCount: tutors.length,
          itemBuilder: (context, index) {
            final tutor = tutors[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tutor.displayName.isEmpty
                          ? 'Tutor @${tutor.tutorCode}'
                          : '${tutor.displayName} (@${tutor.tutorCode})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text('Subjects: ${tutor.subjects.join(', ')}'),
                    Text('Experience: ${tutor.experienceYears} years'),
                    Text('Fee: ${tutor.feeLabel}'),
                    if (tutor.qualifications.isNotEmpty)
                      Text(
                        'Qualifications: ${tutor.qualifications.map((q) => '${q['title']} (${q['institution']})').join('; ')}',
                      ),
                    Text(
                      'Evidence documents: ${tutor.evidenceUrls.length} uploaded',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton(
                          onPressed: () => ref
                              .read(tutorRepositoryProvider)
                              .setVerificationStatus(tutor.userId, 'approved'),
                          child: const Text('Approve'),
                        ),
                        OutlinedButton(
                          onPressed: () => ref
                              .read(tutorRepositoryProvider)
                              .setVerificationStatus(
                                  tutor.userId, 'resubmission'),
                          child: const Text('Ask resubmission'),
                        ),
                        OutlinedButton(
                          onPressed: () => ref
                              .read(tutorRepositoryProvider)
                              .setVerificationStatus(tutor.userId, 'rejected'),
                          child: const Text('Reject'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// User reports triage (FR-17, FR-18).
class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(reportsProvider);
    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load reports.\n$error',
      ),
      data: (reports) {
        if (reports.isEmpty) {
          return const EmptyState(
            icon: Icons.flag_outlined,
            message: 'No reports. The platform is quiet.',
          );
        }
        return ListView.builder(
          itemCount: reports.length,
          itemBuilder: (context, index) {
            final report = reports[index];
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
                            'About ${report.reportedName}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Chip(
                          label: Text(report.status),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(report.reason),
                    if (report.status == 'open') ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () => ref
                                .read(reportRepositoryProvider)
                                .setReportStatus(report.id, 'reviewed'),
                            child: const Text('Mark reviewed'),
                          ),
                          OutlinedButton(
                            onPressed: () => ref
                                .read(reportRepositoryProvider)
                                .setReportStatus(report.id, 'dismissed'),
                            child: const Text('Dismiss'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Commission oversight (FR-15, FR-18).
class _CommissionTab extends ConsumerWidget {
  const _CommissionTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(allPaymentsProvider);
    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load payments.\n$error',
      ),
      data: (payments) {
        if (payments.isEmpty) {
          return const EmptyState(
            icon: Icons.payments_outlined,
            message: 'No payment records yet.',
          );
        }
        final gross = payments.fold<double>(0, (sum, p) => sum + p.amount);
        final commission =
            payments.fold<double>(0, (sum, p) => sum + p.commissionAmount);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Platform commission earned: Rs ${commission.round()}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text('Gross payments: Rs ${gross.round()}'),
                    Text('Payment records: ${payments.length}'),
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
                        ? 'First payment · commission Rs ${payment.commissionAmount.round()}'
                        : 'Repeat payment · no commission',
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
