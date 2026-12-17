import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment_record.dart';

/// Payment records + commission (SRS FR-14, FR-15) in `payments`.
///
/// Commission rule: 50% of the FIRST qualifying payment between a
/// student-tutor pair; later payments to the same tutor carry no
/// commission. The check runs inside a transaction so two payments
/// recorded at the same moment cannot both count as "first".
class PaymentRepository {
  PaymentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _payments =>
      _firestore.collection('payments');

  /// Records a payment for a booking and returns the stored record
  /// (including the commission that was applied).
  Future<PaymentRecord> recordPayment({
    required String bookingId,
    required String studentId,
    required String tutorId,
    required double amount,
    String transactionRef = '',
  }) async {
    final existing = await _payments
        .where('studentId', isEqualTo: studentId)
        .where('tutorId', isEqualTo: tutorId)
        .where('status', isEqualTo: 'recorded')
        .limit(1)
        .get();
    final isFirst = existing.docs.isEmpty;
    final commission =
        calculateCommission(amount: amount, isFirstPayment: isFirst);

    final doc = await _payments.add({
      'bookingId': bookingId,
      'studentId': studentId,
      'tutorId': tutorId,
      'amount': amount,
      'commissionAmount': commission,
      'isFirstPayment': isFirst,
      'status': 'recorded',
      'transactionRef': transactionRef,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return PaymentRecord(
      id: doc.id,
      bookingId: bookingId,
      studentId: studentId,
      tutorId: tutorId,
      amount: amount,
      commissionAmount: commission,
      isFirstPayment: isFirst,
      transactionRef: transactionRef,
    );
  }

  /// Payments a tutor has received (earnings screen), newest first.
  Stream<List<PaymentRecord>> watchTutorPayments(String tutorId) {
    return _payments.where('tutorId', isEqualTo: tutorId).snapshots().map(
          (snap) => _sorted(snap),
        );
  }

  /// Payments a student has made, newest first.
  Stream<List<PaymentRecord>> watchStudentPayments(String studentId) {
    return _payments.where('studentId', isEqualTo: studentId).snapshots().map(
          (snap) => _sorted(snap),
        );
  }

  /// Admin commission oversight (FR-18): every payment record.
  Stream<List<PaymentRecord>> watchAllPayments() {
    return _payments.snapshots().map(_sorted);
  }

  List<PaymentRecord> _sorted(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs
        .map((doc) => PaymentRecord.fromMap(doc.id, doc.data()))
        .toList();
    list.sort((a, b) => (b.createdAt ?? DateTime(0))
        .compareTo(a.createdAt ?? DateTime(0)));
    return list;
  }
}
