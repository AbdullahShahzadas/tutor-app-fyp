import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';

/// A recorded payment for a booking (SRS FR-14) with the platform
/// commission applied (FR-15): 50% on the FIRST qualifying payment
/// between a student-tutor pair, 0% on later payments to the same tutor.
///
/// Stored in the Firestore `payments` collection.
class PaymentRecord {
  final String id;
  final String bookingId;
  final String studentId;
  final String tutorId;
  final double amount;
  final double commissionAmount;
  final bool isFirstPayment;
  final String status; // recorded | refunded
  final String transactionRef;
  final DateTime? createdAt;

  const PaymentRecord({
    required this.id,
    required this.bookingId,
    required this.studentId,
    required this.tutorId,
    required this.amount,
    required this.commissionAmount,
    required this.isFirstPayment,
    this.status = 'recorded',
    this.transactionRef = '',
    this.createdAt,
  });

  /// What the tutor actually receives after commission.
  double get tutorReceives => amount - commissionAmount;

  factory PaymentRecord.fromMap(String id, Map<String, dynamic> map) {
    return PaymentRecord(
      id: id,
      bookingId: map['bookingId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      tutorId: map['tutorId'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      commissionAmount: (map['commissionAmount'] as num?)?.toDouble() ?? 0,
      isFirstPayment: map['isFirstPayment'] as bool? ?? false,
      status: map['status'] as String? ?? 'recorded',
      transactionRef: map['transactionRef'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Pure commission rule (FR-15), kept separate so it is unit-testable.
/// First qualifying payment: platform takes
/// [AppConstants.firstPaymentCommissionRate] (50%). Later payments: 0.
double calculateCommission({
  required double amount,
  required bool isFirstPayment,
}) {
  if (!isFirstPayment || amount <= 0) return 0;
  return amount * AppConstants.firstPaymentCommissionRate;
}
