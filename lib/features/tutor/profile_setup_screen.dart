import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tutor_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/tutor_providers.dart';
import '../../widgets/app_button.dart';

/// Multi-step wizard where a tutor creates their public profile.
///
/// Steps: 1) bio + subjects, 2) qualifications, 3) price + experience,
/// 4) topics. Saving writes to Firestore through [TutorRepository].
/// New profiles always start with verificationStatus 'pending';
/// an admin reviews them later.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const List<String> topicOptions = [
    'Math',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'French',
    'Essay writing',
    'Exam prep',
    'Homework help',
    'Programming',
  ];

  int _step = 0;
  bool _saving = false;
  String? _error;

  final _bio = TextEditingController();
  final _subjects = TextEditingController();
  final _price = TextEditingController();
  final _experience = TextEditingController();

  final _qualTitle = TextEditingController();
  final _qualInstitution = TextEditingController();
  final _qualYear = TextEditingController();

  final List<Map<String, String>> _qualifications = [];
  final Set<String> _topics = {};

  @override
  void dispose() {
    _bio.dispose();
    _subjects.dispose();
    _price.dispose();
    _experience.dispose();
    _qualTitle.dispose();
    _qualInstitution.dispose();
    _qualYear.dispose();
    super.dispose();
  }

  void _addQualification() {
    final title = _qualTitle.text.trim();
    final institution = _qualInstitution.text.trim();
    final year = _qualYear.text.trim();
    if (title.isEmpty || institution.isEmpty) {
      setState(() {
        _error = 'Add a title and a school for the qualification.';
      });
      return;
    }
    setState(() {
      _qualifications.add({
        'title': title,
        'institution': institution,
        'year': year,
      });
      _qualTitle.clear();
      _qualInstitution.clear();
      _qualYear.clear();
      _error = null;
    });
  }

  List<String> _subjectList() => _subjects.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  /// Returns an error message when something is missing or invalid,
  /// or null when the form is ready to save.
  String? _validate() {
    if (_bio.text.trim().isEmpty) {
      return 'Please write a short bio about yourself.';
    }
    if (_subjectList().isEmpty) {
      return 'Please add at least one subject, for example: Math, Physics.';
    }
    final price = double.tryParse(_price.text.trim());
    if (price == null || price <= 0) {
      return 'Please enter a valid hourly price, for example: 40.';
    }
    final experience = int.tryParse(_experience.text.trim());
    if (experience == null || experience < 0) {
      return 'Please enter your years of experience as a whole number, for example: 3.';
    }
    return null;
  }

  Future<void> _save() async {
    final validationError = _validate();
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) {
      setState(() => _error = 'You must be logged in to save a profile.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final profile = TutorProfile(
        userId: uid,
        bio: _bio.text.trim(),
        subjects: _subjectList(),
        qualifications: List.of(_qualifications),
        experienceYears: int.parse(_experience.text.trim()),
        hourlyPrice: double.parse(_price.text.trim()),
        topics: _topics.toList(),
      );
      await ref.read(tutorRepositoryProvider).saveProfile(uid, profile);
      // Reload the profile wherever it is watched.
      ref.invalidate(tutorProfileProvider(uid));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved! An admin will review it soon.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      setState(() {
        _error =
            'Could not save your profile. Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your tutor profile')),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 3) {
            setState(() => _step++);
          }
        },
        onStepCancel: () {
          if (_step > 0) {
            setState(() => _step--);
          }
        },
        controlsBuilder: (context, details) {
          final isLast = _step == 3;
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (_step > 0)
                      TextButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Back'),
                      ),
                    if (_step > 0) const SizedBox(width: 8),
                    if (!isLast)
                      FilledButton(
                        onPressed: details.onStepContinue,
                        child: const Text('Continue'),
                      )
                    else
                      Expanded(
                        child: AppButton(
                          label: 'Save profile',
                          onPressed: _save,
                          loading: _saving,
                        ),
                      ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('About you'),
            isActive: _step >= 0,
            content: Column(
              children: [
                TextField(
                  controller: _bio,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Short bio',
                    hintText:
                        'Tell students about yourself and how you teach.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _subjects,
                  decoration: const InputDecoration(
                    labelText: 'Subjects (separate with commas)',
                    hintText: 'Math, Physics',
                  ),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Qualifications'),
            isActive: _step >= 1,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add your degrees or certificates. This step is optional.',
                ),
                const SizedBox(height: 8),
                for (final q in _qualifications)
                  Card(
                    child: ListTile(
                      title: Text(q['title'] ?? ''),
                      subtitle: Text(
                        '${q['institution'] ?? ''}'
                        '${(q['year'] ?? '').isNotEmpty ? ' (${q['year']})' : ''}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove',
                        onPressed: () =>
                            setState(() => _qualifications.remove(q)),
                      ),
                    ),
                  ),
                TextField(
                  controller: _qualTitle,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'BSc Mathematics',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qualInstitution,
                  decoration: const InputDecoration(
                    labelText: 'School or university',
                    hintText: 'University of Toronto',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qualYear,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Year (optional)',
                    hintText: '2022',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _addQualification,
                  icon: const Icon(Icons.add),
                  label: const Text('Add qualification'),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Price and experience'),
            isActive: _step >= 2,
            content: Column(
              children: [
                TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Hourly price (CAD)',
                    hintText: '40',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _experience,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Years of teaching experience',
                    hintText: '3',
                  ),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Topics'),
            isActive: _step >= 3,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pick the topics students can choose when they book you.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: topicOptions.map((topic) {
                    final selected = _topics.contains(topic);
                    return FilterChip(
                      label: Text(topic),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        if (selected) {
                          _topics.remove(topic);
                        } else {
                          _topics.add(topic);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
