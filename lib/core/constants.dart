/// App-wide constants. Keep secrets out of here.
class AppConstants {
  static const String appName = 'Tutor Finder';
  static const String appTagline = 'Find a tutor. Book a lesson.';

  /// Platform commission on the first qualifying payment between a
  /// student and a tutor (SRS FR-15). 0.5 = 50%.
  static const double firstPaymentCommissionRate = 0.5;

  /// Subjects offered in search filters and profile setup.
  static const List<String> subjects = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'Urdu',
    'Computer Science',
    'Islamiyat',
    'Pakistan Studies',
    'Accounting',
    'Economics',
    'Quran',
  ];

  /// Cities for the location filter (launch market: Pakistan).
  static const List<String> cities = [
    'Lahore',
    'Karachi',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Online only',
  ];
}
