import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/models/payment_record.dart';

void main() {
  group('calculateCommission (FR-15)', () {
    test('first payment: platform takes 50%', () {
      expect(
        calculateCommission(amount: 2000, isFirstPayment: true),
        1000,
      );
    });

    test('repeat payment to same tutor: no commission', () {
      expect(
        calculateCommission(amount: 2000, isFirstPayment: false),
        0,
      );
    });

    test('zero or negative amount: no commission', () {
      expect(calculateCommission(amount: 0, isFirstPayment: true), 0);
      expect(calculateCommission(amount: -500, isFirstPayment: true), 0);
    });
  });
}
