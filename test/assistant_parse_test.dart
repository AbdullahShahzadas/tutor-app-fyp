import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/services/assistant_service.dart';

void main() {
  group('AssistantService.parse (FR-09, FR-10)', () {
    test('extracts @TutorID code', () {
      final query = AssistantService.parse('show me @T1024 please');
      expect(query.tutorCode, 'T1024');
    });

    test('extracts subject, city, and budget', () {
      final query =
          AssistantService.parse('Physics tutor in Lahore under 2000');
      expect(query.subject, 'Physics');
      expect(query.city, 'Lahore');
      expect(query.maxBudget, 2000);
    });

    test('understands short forms like math', () {
      final query = AssistantService.parse('I need a math tutor');
      expect(query.subject, 'Mathematics');
    });

    test('plain greeting matches nothing', () {
      final query = AssistantService.parse('hello');
      expect(query.tutorCode, isNull);
      expect(query.subject, isNull);
      expect(query.maxBudget, isNull);
    });
  });
}
