/// A student's learning requirements (SRS FR-02), stored in the
/// Firestore `studentProfiles` collection, keyed by the student's UID.
/// Used to pre-fill search filters and help the AI assistant.
class StudentProfile {
  final String userId;
  final String level; // e.g. Matric, FSc, O Level, A Level
  final List<String> subjects;
  final String city;
  final double budgetPerHour; // PKR, 0 = not set
  final String goals;

  const StudentProfile({
    required this.userId,
    this.level = '',
    this.subjects = const [],
    this.city = '',
    this.budgetPerHour = 0,
    this.goals = '',
  });

  factory StudentProfile.fromMap(String userId, Map<String, dynamic> map) {
    final subjects = map['subjects'];
    return StudentProfile(
      userId: userId,
      level: map['level'] as String? ?? '',
      subjects:
          subjects is List ? subjects.whereType<String>().toList() : [],
      city: map['city'] as String? ?? '',
      budgetPerHour: (map['budgetPerHour'] as num?)?.toDouble() ?? 0,
      goals: map['goals'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'level': level,
      'subjects': subjects,
      'city': city,
      'budgetPerHour': budgetPerHour,
      'goals': goals,
    };
  }
}
