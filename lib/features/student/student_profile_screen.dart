import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../models/student_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/app_button.dart';

/// Student learning requirements (SRS FR-02): level, subjects, city,
/// budget, and goals. Helps search and the AI assistant.
class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  final _level = TextEditingController();
  final _budget = TextEditingController();
  final _goals = TextEditingController();
  final Set<String> _subjects = {};
  String? _city;
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _level.dispose();
    _budget.dispose();
    _goals.dispose();
    super.dispose();
  }

  void _fillFrom(StudentProfile? profile) {
    if (_loaded || profile == null) return;
    _loaded = true;
    _level.text = profile.level;
    _goals.text = profile.goals;
    if (profile.budgetPerHour > 0) {
      _budget.text = profile.budgetPerHour.round().toString();
    }
    _subjects.addAll(profile.subjects);
    _city = profile.city.isEmpty ? null : profile.city;
  }

  Future<void> _save() async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(studentRepositoryProvider).saveProfile(
            me.uid,
            StudentProfile(
              userId: me.uid,
              level: _level.text.trim(),
              subjects: _subjects.toList(),
              city: _city ?? '',
              budgetPerHour: double.tryParse(_budget.text.trim()) ?? 0,
              goals: _goals.text.trim(),
            ),
          );
      ref.invalidate(studentProfileProvider(me.uid));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Learning profile saved.')),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me != null) {
      _fillFrom(ref.watch(studentProfileProvider(me.uid)).valueOrNull);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My learning profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _level,
            decoration: const InputDecoration(
              labelText: 'Class / level',
              hintText: 'e.g. Matric, FSc, O Level, A Level',
            ),
          ),
          const SizedBox(height: 16),
          const Text('Subjects I need help with'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: AppConstants.subjects.map((subject) {
              final selected = _subjects.contains(subject);
              return FilterChip(
                label: Text(subject),
                selected: selected,
                onSelected: (_) => setState(() {
                  if (selected) {
                    _subjects.remove(subject);
                  } else {
                    _subjects.add(subject);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _city,
            decoration: const InputDecoration(labelText: 'City'),
            items: AppConstants.cities
                .map((city) =>
                    DropdownMenuItem(value: city, child: Text(city)))
                .toList(),
            onChanged: (value) => setState(() => _city = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Budget per hour (Rs, optional)',
              hintText: 'e.g. 1500',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goals,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Learning goals',
              hintText: 'e.g. Board exam preparation, weak in algebra',
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Save learning profile',
            onPressed: _save,
            loading: _saving,
          ),
        ],
      ),
    );
  }
}
