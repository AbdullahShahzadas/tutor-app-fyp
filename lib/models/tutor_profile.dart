/// How a tutor charges (SRS FR-08).
enum FeeType { perHour, perLecture, negotiable }

FeeType parseFeeType(String? raw) {
  return FeeType.values.firstWhere(
    (type) => type.name == raw,
    orElse: () => FeeType.perHour,
  );
}

/// How lessons are delivered.
enum TeachingMode { online, inPerson, both }

TeachingMode parseTeachingMode(String? raw) {
  return TeachingMode.values.firstWhere(
    (mode) => mode.name == raw,
    orElse: () => TeachingMode.online,
  );
}

/// A tutor's public profile, stored in the Firestore `tutorProfiles`
/// collection. One document per tutor; the document ID is the tutor's
/// Firebase Auth UID.
///
/// `verificationStatus` is decided by an admin, never by the tutor:
/// new profiles always start as 'pending'. [TutorRepository.saveProfile]
/// enforces this and ignores any client-supplied value.
/// Values: pending | approved | rejected | resubmission.
///
/// `displayName` is copied here on purpose: the `users` collection is
/// private (owner/admin only), so search cards read the name from here.
///
/// `tutorCode` is the public @TutorID handle (SRS FR-10), e.g. @T1024.
/// Students can type it in the AI assistant to jump to this tutor.
class TutorProfile {
  final String userId;
  final String displayName;
  final String tutorCode;
  final String bio;
  final List<String> subjects;
  final List<Map<String, String>> qualifications;

  /// Download URLs of uploaded qualification evidence (FR-04).
  final List<String> evidenceUrls;
  final int experienceYears;
  final String city;
  final TeachingMode teachingMode;
  final String availability;

  /// Fee structure (FR-08). [feeAmount] is in PKR and is 0 when the
  /// fee type is negotiable.
  final FeeType feeType;
  final double feeAmount;

  /// Kept for search sorting/filtering and older documents.
  /// Equals [feeAmount] for per-hour tutors.
  final double hourlyPrice;

  final List<String> topics;
  final String verificationStatus;
  final double ratingAverage;
  final int ratingCount;

  const TutorProfile({
    required this.userId,
    this.displayName = '',
    this.tutorCode = '',
    required this.bio,
    required this.subjects,
    required this.qualifications,
    this.evidenceUrls = const [],
    required this.experienceYears,
    this.city = '',
    this.teachingMode = TeachingMode.online,
    this.availability = '',
    this.feeType = FeeType.perHour,
    this.feeAmount = 0,
    required this.hourlyPrice,
    required this.topics,
    this.verificationStatus = 'pending',
    this.ratingAverage = 0,
    this.ratingCount = 0,
  });

  bool get isVerified => verificationStatus == 'approved';

  /// Human fee label, e.g. "Rs 1,500/hour", "Rs 2,000/lecture",
  /// or "Negotiable".
  String get feeLabel {
    switch (feeType) {
      case FeeType.perHour:
        return 'Rs ${_money(feeAmount)}/hour';
      case FeeType.perLecture:
        return 'Rs ${_money(feeAmount)}/lecture';
      case FeeType.negotiable:
        return 'Negotiable';
    }
  }

  String get modeLabel {
    switch (teachingMode) {
      case TeachingMode.online:
        return 'Online';
      case TeachingMode.inPerson:
        return 'In person';
      case TeachingMode.both:
        return 'Online + in person';
    }
  }

  static String _money(double value) {
    final whole = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
      buffer.write(whole[i]);
    }
    return buffer.toString();
  }

  factory TutorProfile.fromMap(String userId, Map<String, dynamic> map) {
    final feeAmount = (map['feeAmount'] as num?)?.toDouble() ??
        (map['hourlyPrice'] as num?)?.toDouble() ??
        0;
    return TutorProfile(
      userId: userId,
      displayName: map['displayName'] as String? ?? '',
      tutorCode: map['tutorCode'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      subjects: _stringList(map['subjects']),
      qualifications: _qualificationList(map['qualifications']),
      evidenceUrls: _stringList(map['evidenceUrls']),
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      city: map['city'] as String? ?? '',
      teachingMode: parseTeachingMode(map['teachingMode'] as String?),
      availability: map['availability'] as String? ?? '',
      feeType: parseFeeType(map['feeType'] as String?),
      feeAmount: feeAmount,
      hourlyPrice:
          (map['hourlyPrice'] as num?)?.toDouble() ?? feeAmount,
      topics: _stringList(map['topics']),
      verificationStatus: map['verificationStatus'] as String? ?? 'pending',
      ratingAverage: (map['ratingAverage'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'displayName': displayName,
      'tutorCode': tutorCode,
      'bio': bio,
      'subjects': subjects,
      'qualifications': qualifications,
      'evidenceUrls': evidenceUrls,
      'experienceYears': experienceYears,
      'city': city,
      'teachingMode': teachingMode.name,
      'availability': availability,
      'feeType': feeType.name,
      'feeAmount': feeAmount,
      'hourlyPrice': hourlyPrice,
      'topics': topics,
      'verificationStatus': verificationStatus,
      'ratingAverage': ratingAverage,
      'ratingCount': ratingCount,
    };
  }

  /// Deterministic public handle for a tutor, e.g. uid -> "T4821".
  /// Students type @T4821 in the assistant to reach this tutor (FR-10).
  static String codeForUid(String uid) {
    var hash = 0;
    for (final unit in uid.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return 'T${1000 + (hash % 9000)}';
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return [];
    return value.whereType<String>().toList();
  }

  static List<Map<String, String>> _qualificationList(Object? value) {
    if (value is! List) return [];
    return value.whereType<Map>().map((item) {
      return {
        'title': item['title']?.toString() ?? '',
        'institution': item['institution']?.toString() ?? '',
        'year': item['year']?.toString() ?? '',
      };
    }).toList();
  }
}
