import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/models/tutor_profile.dart';
import 'package:tutor_app_fyp/repositories/tutor_repository.dart';

TutorProfile tutor({
  required String name,
  List<String> subjects = const ['Physics'],
  String city = 'Lahore',
  double fee = 1500,
  FeeType feeType = FeeType.perHour,
  String status = 'approved',
}) {
  return TutorProfile(
    userId: name,
    displayName: name,
    bio: 'Teaches well',
    subjects: subjects,
    qualifications: const [],
    experienceYears: 5,
    city: city,
    feeType: feeType,
    feeAmount: fee,
    hourlyPrice: fee,
    topics: const [],
    verificationStatus: status,
  );
}

void main() {
  final tutors = [
    tutor(name: 'Ayesha', fee: 1200),
    tutor(name: 'Bilal', subjects: ['Mathematics'], city: 'Karachi', fee: 3000),
    tutor(name: 'Chen', fee: 0, feeType: FeeType.negotiable),
    tutor(name: 'Dana', status: 'pending'),
  ];

  group('filterTutors (FR-06)', () {
    test('verifiedOnly hides pending tutors', () {
      final results = filterTutors(tutors, verifiedOnly: true);
      expect(results.map((t) => t.displayName),
          isNot(contains('Dana')));
    });

    test('subject filter matches case-insensitively', () {
      final results = filterTutors(tutors, subject: 'physics');
      expect(results.map((t) => t.displayName),
          containsAll(['Ayesha', 'Chen']));
    });

    test('budget filter keeps negotiable tutors', () {
      final results = filterTutors(tutors, maxFee: 2000);
      expect(results.map((t) => t.displayName),
          containsAll(['Ayesha', 'Chen']));
      expect(results.map((t) => t.displayName),
          isNot(contains('Bilal')));
    });

    test('city filter works', () {
      final results = filterTutors(tutors, city: 'Karachi');
      expect(results.single.displayName, 'Bilal');
    });
  });

  group('TutorProfile helpers', () {
    test('fee labels', () {
      expect(tutor(name: 'A', fee: 1500).feeLabel, 'Rs 1,500/hour');
      expect(
        tutor(name: 'B', fee: 2000, feeType: FeeType.perLecture).feeLabel,
        'Rs 2,000/lecture',
      );
      expect(
        tutor(name: 'C', fee: 0, feeType: FeeType.negotiable).feeLabel,
        'Negotiable',
      );
    });

    test('tutor code is deterministic and well-formed', () {
      final code = TutorProfile.codeForUid('some-uid-123');
      expect(code, TutorProfile.codeForUid('some-uid-123'));
      expect(RegExp(r'^T\d{4}$').hasMatch(code), isTrue);
    });
  });
}
