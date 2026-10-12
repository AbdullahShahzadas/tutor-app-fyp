/// A tutor's public profile, stored in the Firestore `tutorProfiles`
/// collection. One document per tutor; the document ID is the tutor's
/// Firebase Auth UID.
///
/// `verificationStatus` is decided by an admin, never by the tutor:
/// new profiles always start as 'pending'. [TutorRepository.saveProfile]
/// enforces this and ignores any client-supplied value.
class TutorProfile {
  final String userId;
  final String bio;
  final List<String> subjects;
  final List<Map<String, String>> qualifications;
  final int experienceYears;
  final double hourlyPrice; // CAD
  final List<String> topics;
  final String verificationStatus; // pending | approved | rejected

  const TutorProfile({
    required this.userId,
    required this.bio,
    required this.subjects,
    required this.qualifications,
    required this.experienceYears,
    required this.hourlyPrice,
    required this.topics,
    this.verificationStatus = 'pending',
  });

  factory TutorProfile.fromMap(String userId, Map<String, dynamic> map) {
    return TutorProfile(
      userId: userId,
      bio: map['bio'] as String? ?? '',
      subjects: _stringList(map['subjects']),
      qualifications: _qualificationList(map['qualifications']),
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      hourlyPrice: (map['hourlyPrice'] as num?)?.toDouble() ?? 0,
      topics: _stringList(map['topics']),
      verificationStatus: map['verificationStatus'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bio': bio,
      'subjects': subjects,
      'qualifications': qualifications,
      'experienceYears': experienceYears,
      'hourlyPrice': hourlyPrice,
      'topics': topics,
      'verificationStatus': verificationStatus,
    };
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
