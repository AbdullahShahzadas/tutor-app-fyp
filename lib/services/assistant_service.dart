import '../core/constants.dart';
import '../models/tutor_profile.dart';
import '../repositories/tutor_repository.dart';

/// What the AI assistant understood from a student message.
class AssistantQuery {
  /// @TutorID code found in the message, e.g. "T1024" (FR-10).
  final String? tutorCode;

  /// Subject mentioned, e.g. "Physics" (FR-09).
  final String? subject;

  /// Budget ceiling in PKR mentioned, e.g. "under 2000".
  final double? maxBudget;

  /// City mentioned, e.g. "Lahore".
  final String? city;

  const AssistantQuery({
    this.tutorCode,
    this.subject,
    this.maxBudget,
    this.city,
  });
}

/// One assistant reply: text plus tutor cards to show under it.
class AssistantReply {
  final String text;
  final List<TutorProfile> tutors;

  const AssistantReply({required this.text, this.tutors = const []});
}

/// AI tutor assistant (SRS FR-09, FR-10).
///
/// Rules from the SRS that this implementation follows:
/// - Recommendations come ONLY from real, current tutor listings.
///   It never invents tutor profiles, credentials, prices, or
///   availability. If nothing matches, it says so.
/// - AI replies are clearly separated from real-tutor messages:
///   this screen is labeled "AI Assistant" and a tutor is only
///   contacted when the student taps Message/Call/Book.
/// - Typing @TutorID selects that tutor; it does not send them
///   anything by itself.
class AssistantService {
  AssistantService(this._tutors);

  final TutorRepository _tutors;

  static final RegExp _codePattern = RegExp(r'@(T\d{3,6})', caseSensitive: false);
  static final RegExp _budgetPattern = RegExp(
    r'(?:under|below|max|maximum|budget|rs\.?|pkr)\s*([\d,]+)',
    caseSensitive: false,
  );

  /// Pure parsing step (unit-tested): extracts @code, subject,
  /// budget, and city from free text.
  static AssistantQuery parse(String message) {
    final lower = message.toLowerCase();

    String? code;
    final codeMatch = _codePattern.firstMatch(message);
    if (codeMatch != null) code = codeMatch.group(1)!.toUpperCase();

    String? subject;
    for (final candidate in AppConstants.subjects) {
      if (lower.contains(candidate.toLowerCase())) {
        subject = candidate;
        break;
      }
    }
    // Common short forms students type.
    subject ??= switch (true) {
      _ when lower.contains('math') => 'Mathematics',
      _ when lower.contains('cs') || lower.contains('computer') =>
        'Computer Science',
      _ when lower.contains('chem') => 'Chemistry',
      _ when lower.contains('bio') => 'Biology',
      _ => null,
    };

    double? budget;
    final budgetMatch = _budgetPattern.firstMatch(message);
    if (budgetMatch != null) {
      budget = double.tryParse(budgetMatch.group(1)!.replaceAll(',', ''));
    }

    String? city;
    for (final candidate in AppConstants.cities) {
      if (candidate != 'Online only' &&
          lower.contains(candidate.toLowerCase())) {
        city = candidate;
        break;
      }
    }

    return AssistantQuery(
      tutorCode: code,
      subject: subject,
      maxBudget: budget,
      city: city,
    );
  }

  /// Answers one student message using live approved listings.
  Future<AssistantReply> reply(String message) async {
    final query = parse(message);

    // @TutorID routing (FR-10): select that exact tutor.
    if (query.tutorCode != null) {
      final tutor = await _tutors.findByTutorCode(query.tutorCode!);
      if (tutor == null) {
        return AssistantReply(
          text:
              'I could not find an approved tutor with code @${query.tutorCode}. '
              'Check the code and try again — I only show real, verified listings.',
        );
      }
      return AssistantReply(
        text:
            'Here is @${tutor.tutorCode} — ${tutor.displayName}. '
            'Nothing has been sent to them yet. Tap Message, Call, or Book '
            'on their profile when you are ready.',
        tutors: [tutor],
      );
    }

    // Platform questions the assistant can answer directly.
    final lower = message.toLowerCase();
    if (lower.contains('commission') || lower.contains('fee charge')) {
      return const AssistantReply(
        text:
            'Tutor fees are set by each tutor: per hour, per lecture, or '
            'negotiable. The platform commission is 50% of the first '
            'payment with a tutor you found through the app; later '
            'payments to the same tutor have no commission.',
      );
    }
    if (lower.contains('verified') || lower.contains('verification')) {
      return const AssistantReply(
        text:
            'A "Verified" badge means an admin reviewed the tutor\'s '
            'degree/qualification documents. Only approved tutors are '
            'shown in search and in my recommendations.',
      );
    }

    // Tutor discovery (FR-09): filter real listings only.
    final all = await _tutors.watchApprovedTutors().first;
    final matches = filterTutors(
      all,
      subject: query.subject,
      city: query.city,
      maxFee: query.maxBudget,
      verifiedOnly: true,
    ).take(5).toList();

    if (matches.isEmpty) {
      final what = [
        if (query.subject != null) query.subject,
        if (query.city != null) 'in ${query.city}',
        if (query.maxBudget != null)
          'under Rs ${query.maxBudget!.round()}',
      ].join(' ');
      return AssistantReply(
        text:
            'No approved tutors match ${what.isEmpty ? 'that yet' : what}. '
            'I will not invent listings — try a different subject, city, '
            'or a higher budget, or browse Search.',
      );
    }

    final intro = StringBuffer('I found ${matches.length} approved '
        'tutor${matches.length == 1 ? '' : 's'}');
    if (query.subject != null) intro.write(' for ${query.subject}');
    if (query.city != null) intro.write(' in ${query.city}');
    if (query.maxBudget != null) {
      intro.write(' under Rs ${query.maxBudget!.round()}');
    }
    intro.write('. Tap a card to see the full profile, fees, and '
        'verification status.');
    return AssistantReply(text: intro.toString(), tutors: matches);
  }
}
