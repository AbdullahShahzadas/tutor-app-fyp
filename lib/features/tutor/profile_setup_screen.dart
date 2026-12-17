import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../models/tutor_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/tutor_providers.dart';
import '../../widgets/app_button.dart';

/// Multi-step wizard where a tutor creates/edits their public profile
/// (SRS FR-03, FR-04, FR-08).
///
/// Steps: 1) bio + subjects + city + mode, 2) qualifications +
/// evidence upload, 3) fee type/amount + experience + availability,
/// 4) topics. Saving writes to Firestore through [TutorRepository].
/// New profiles always start with verificationStatus 'pending';
/// an admin reviews the documents later (FR-05).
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
    'Urdu',
    'Essay writing',
    'Exam prep',
    'Homework help',
    'Programming',
  ];

  int _step = 0;
  bool _saving = false;
  bool _uploading = false;
  bool _loaded = false;
  String? _error;

  final _bio = TextEditingController();
  final _subjects = TextEditingController();
  final _feeAmount = TextEditingController();
  final _experience = TextEditingController();
  final _availability = TextEditingController();

  final _qualTitle = TextEditingController();
  final _qualInstitution = TextEditingController();
  final _qualYear = TextEditingController();

  final List<Map<String, String>> _qualifications = [];
  final List<String> _evidenceUrls = [];
  final Set<String> _topics = {};
  String? _city;
  TeachingMode _mode = TeachingMode.online;
  FeeType _feeType = FeeType.perHour;

  @override
  void dispose() {
    _bio.dispose();
    _subjects.dispose();
    _feeAmount.dispose();
    _experience.dispose();
    _availability.dispose();
    _qualTitle.dispose();
    _qualInstitution.dispose();
    _qualYear.dispose();
    super.dispose();
  }

  void _fillFrom(TutorProfile? profile) {
    if (_loaded || profile == null) return;
    _loaded = true;
    _bio.text = profile.bio;
    _subjects.text = profile.subjects.join(', ');
    _availability.text = profile.availability;
    if (profile.feeAmount > 0) {
      _feeAmount.text = profile.feeAmount.round().toString();
    }
    _experience.text = profile.experienceYears.toString();
    _qualifications.addAll(profile.qualifications);
    _evidenceUrls.addAll(profile.evidenceUrls);
    _topics.addAll(profile.topics);
    _city = profile.city.isEmpty ? null : profile.city;
    _mode = profile.teachingMode;
    _feeType = profile.feeType;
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

  /// Picks a degree/certificate photo and uploads it as evidence
  /// for admin verification (FR-04).
  Future<void> _uploadEvidence() async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      final url = await ref
          .read(tutorRepositoryProvider)
          .uploadEvidence(uid, File(picked.path));
      setState(() => _evidenceUrls.add(url));
    } catch (_) {
      setState(() => _error =
          'Upload failed. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  List<String> _subjectList() => _subjects.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  String? _validate() {
    if (_bio.text.trim().isEmpty) {
      return 'Please write a short bio about yourself.';
    }
    if (_subjectList().isEmpty) {
      return 'Please add at least one subject, for example: Mathematics, Physics.';
    }
    if (_feeType != FeeType.negotiable) {
      final fee = double.tryParse(_feeAmount.text.trim());
      if (fee == null || fee <= 0) {
        return 'Please enter a valid fee in Rs, for example: 1500.';
      }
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
    final me = ref.read(currentUserProvider);
    if (me == null) {
      setState(() => _error = 'You must be logged in to save a profile.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final feeAmount = _feeType == FeeType.negotiable
          ? 0.0
          : double.parse(_feeAmount.text.trim());
      final profile = TutorProfile(
        userId: me.uid,
        displayName: me.displayName,
        bio: _bio.text.trim(),
        subjects: _subjectList(),
        qualifications: List.of(_qualifications),
        evidenceUrls: List.of(_evidenceUrls),
        experienceYears: int.parse(_experience.text.trim()),
        city: _city ?? '',
        teachingMode: _mode,
        availability: _availability.text.trim(),
        feeType: _feeType,
        feeAmount: feeAmount,
        hourlyPrice: feeAmount,
        topics: _topics.toList(),
      );
      await ref.read(tutorRepositoryProvider).saveProfile(me.uid, profile);
      ref.invalidate(tutorProfileProvider(me.uid));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Profile saved! An admin will review your documents.'),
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
    final me = ref.watch(currentUserProvider);
    if (me != null) {
      _fillFrom(ref.watch(tutorProfileProvider(me.uid)).valueOrNull);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My tutor profile')),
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
                    hintText: 'Mathematics, Physics',
                  ),
                ),
                const SizedBox(height: 12),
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
                SegmentedButton<TeachingMode>(
                  segments: const [
                    ButtonSegment(
                        value: TeachingMode.online, label: Text('Online')),
                    ButtonSegment(
                        value: TeachingMode.inPerson,
                        label: Text('In person')),
                    ButtonSegment(
                        value: TeachingMode.both, label: Text('Both')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) =>
                      setState(() => _mode = selection.first),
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
                  'Add your degrees or certificates, then upload a photo '
                  'of each as evidence. An admin verifies them before '
                  'your profile shows a Verified badge.',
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
                    hintText: 'University of the Punjab',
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
                const SizedBox(height: 16),
                Text(
                  'Evidence uploaded: ${_evidenceUrls.length} document(s)',
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _uploading ? null : _uploadEvidence,
                  icon: _uploading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_file),
                  label: const Text('Upload degree / certificate photo'),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Fee and experience'),
            isActive: _step >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<FeeType>(
                  segments: const [
                    ButtonSegment(
                        value: FeeType.perHour, label: Text('Per hour')),
                    ButtonSegment(
                        value: FeeType.perLecture,
                        label: Text('Per lecture')),
                    ButtonSegment(
                        value: FeeType.negotiable,
                        label: Text('Negotiable')),
                  ],
                  selected: {_feeType},
                  onSelectionChanged: (selection) =>
                      setState(() => _feeType = selection.first),
                ),
                if (_feeType != FeeType.negotiable) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _feeAmount,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _feeType == FeeType.perHour
                          ? 'Fee per hour (Rs)'
                          : 'Fee per lecture (Rs)',
                      hintText: '1500',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _experience,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Years of teaching experience',
                    hintText: '3',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _availability,
                  decoration: const InputDecoration(
                    labelText: 'Availability',
                    hintText: 'e.g. Weekdays 4-8 pm, weekends mornings',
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
