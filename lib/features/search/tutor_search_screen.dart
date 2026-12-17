import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../models/tutor_profile.dart';
import '../../providers/feature_providers.dart';
import '../../repositories/tutor_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/tutor_card.dart';
import 'tutor_detail_screen.dart';

/// Tutor search with filters (SRS FR-06): subject, city, teaching
/// mode, maximum fee. Only admin-approved tutors are listed.
class TutorSearchScreen extends ConsumerStatefulWidget {
  const TutorSearchScreen({super.key});

  @override
  ConsumerState<TutorSearchScreen> createState() => _TutorSearchScreenState();
}

class _TutorSearchScreenState extends ConsumerState<TutorSearchScreen> {
  final _query = TextEditingController();
  String? _subject;
  String? _city;
  TeachingMode? _mode;
  double? _maxFee;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tutorsAsync = ref.watch(approvedTutorsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Find a tutor')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _query,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Search by name, subject, or topic',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _filterDropdown<String>(
                  label: 'Subject',
                  value: _subject,
                  items: AppConstants.subjects,
                  onChanged: (value) => setState(() => _subject = value),
                ),
                const SizedBox(width: 8),
                _filterDropdown<String>(
                  label: 'City',
                  value: _city,
                  items: AppConstants.cities,
                  onChanged: (value) => setState(() => _city = value),
                ),
                const SizedBox(width: 8),
                _filterDropdown<TeachingMode>(
                  label: 'Mode',
                  value: _mode,
                  items: TeachingMode.values,
                  labelOf: (mode) => switch (mode) {
                    TeachingMode.online => 'Online',
                    TeachingMode.inPerson => 'In person',
                    TeachingMode.both => 'Both',
                  },
                  onChanged: (value) => setState(() => _mode = value),
                ),
                const SizedBox(width: 8),
                _filterDropdown<double>(
                  label: 'Max fee',
                  value: _maxFee,
                  items: const [1000, 1500, 2000, 3000, 5000],
                  labelOf: (fee) => 'Rs ${fee.round()}',
                  onChanged: (value) => setState(() => _maxFee = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: tutorsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                message: 'Could not load tutors.\n$error',
              ),
              data: (tutors) {
                final results = filterTutors(
                  tutors,
                  query: _query.text,
                  subject: _subject,
                  city: _city,
                  mode: _mode,
                  maxFee: _maxFee,
                  verifiedOnly: true,
                );
                if (results.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    message:
                        'No approved tutors match these filters yet.\nTry widening the search.',
                  );
                }
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final tutor = results[index];
                    return TutorCard(
                      tutor: tutor,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TutorDetailScreen(tutorId: tutor.userId),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    String Function(T)? labelOf,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButton<T?>(
      value: value,
      hint: Text(label),
      items: [
        DropdownMenuItem<T?>(value: null, child: Text('$label: Any')),
        ...items.map(
          (item) => DropdownMenuItem<T?>(
            value: item,
            child: Text(labelOf?.call(item) ?? item.toString()),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
