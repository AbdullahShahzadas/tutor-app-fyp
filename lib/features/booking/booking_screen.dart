import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../models/booking.dart';
import '../../models/tutor_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/app_button.dart';

/// Booking request form (SRS FR-13): subject, lesson topic proposed
/// by the student, preferred date/time, and the agreed fee copied
/// from the tutor profile. The tutor accepts or rejects it.
class BookingScreen extends ConsumerStatefulWidget {
  final TutorProfile tutor;

  const BookingScreen({super.key, required this.tutor});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _topic = TextEditingController();
  final _offeredFee = TextEditingController();
  String? _subject;
  DateTime? _dateTime;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _subject = widget.tutor.subjects.isNotEmpty
        ? widget.tutor.subjects.first
        : null;
    if (widget.tutor.feeType == FeeType.negotiable) {
      _offeredFee.text = '';
    }
  }

  @override
  void dispose() {
    _topic.dispose();
    _offeredFee.dispose();
    super.dispose();
  }

  double get _price {
    if (widget.tutor.feeType == FeeType.negotiable) {
      return double.tryParse(_offeredFee.text.trim()) ?? 0;
    }
    return widget.tutor.feeAmount;
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 16, minute: 0),
    );
    if (time == null) return;
    setState(() {
      _dateTime =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    if (_subject == null || _topic.text.trim().isEmpty) {
      setState(() => _error = 'Pick a subject and write the lesson topic.');
      return;
    }
    if (_price <= 0) {
      setState(() => _error = 'Enter the fee you are offering (Rs).');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(bookingRepositoryProvider).createBooking(
            Booking(
              id: '',
              studentId: me.uid,
              studentName: me.displayName,
              tutorId: widget.tutor.userId,
              tutorName: widget.tutor.displayName,
              subject: _subject!,
              topic: _topic.text.trim(),
              price: _price,
              feeType: widget.tutor.feeType.name,
              dateTime: _dateTime,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Booking request sent. The tutor will accept or reject it.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      setState(() => _error = 'Could not send the request: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tutor = widget.tutor;
    return Scaffold(
      appBar: AppBar(title: Text('Book ${tutor.displayName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Fee: ${tutor.feeLabel}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(labelText: 'Subject'),
            items: (tutor.subjects.isEmpty
                    ? AppConstants.subjects
                    : tutor.subjects)
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (value) => setState(() => _subject = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _topic,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Lesson topic',
              hintText: 'e.g. Quadratic equations, chapter 4',
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(
              _dateTime == null
                  ? 'Preferred date and time (optional)'
                  : _dateTime.toString().substring(0, 16),
            ),
            trailing: TextButton(
              onPressed: _pickDateTime,
              child: const Text('Pick'),
            ),
          ),
          if (tutor.feeType == FeeType.negotiable) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _offeredFee,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Your offered fee (Rs)',
                hintText: 'e.g. 1500',
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Platform commission (50%) applies only to your first '
            'payment with this tutor. Later payments have no commission.',
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: 'Send booking request',
            onPressed: _submit,
            loading: _saving,
          ),
        ],
      ),
    );
  }
}
