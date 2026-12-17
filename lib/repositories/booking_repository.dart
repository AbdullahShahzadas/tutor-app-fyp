import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';

/// Booking records (SRS FR-13) in the Firestore `bookings` collection.
/// The status state machine is enforced in firestore.rules; this
/// repository only sends the transitions the rules allow:
/// tutor pending->accepted/rejected, student ->cancelled,
/// and completion after the lesson.
class BookingRepository {
  BookingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('bookings');

  /// Student creates a booking request (always starts 'pending').
  Future<String> createBooking(Booking booking) async {
    final doc = await _bookings.add(booking.toCreateMap());
    return doc.id;
  }

  /// Live bookings where the user is the student, newest first.
  Stream<List<Booking>> watchStudentBookings(String studentId) {
    return _bookings
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map(_toBookings);
  }

  /// Live bookings where the user is the tutor, newest first.
  Stream<List<Booking>> watchTutorBookings(String tutorId) {
    return _bookings
        .where('tutorId', isEqualTo: tutorId)
        .snapshots()
        .map(_toBookings);
  }

  List<Booking> _toBookings(QuerySnapshot<Map<String, dynamic>> snap) {
    final bookings =
        snap.docs.map((doc) => Booking.fromMap(doc.id, doc.data())).toList();
    bookings.sort((a, b) => (b.createdAt ?? DateTime(0))
        .compareTo(a.createdAt ?? DateTime(0)));
    return bookings;
  }

  /// Tutor accepts or rejects a pending request.
  Future<void> tutorDecision(String bookingId, {required bool accept}) {
    return _bookings.doc(bookingId).update({
      'status':
          accept ? BookingStatus.accepted.name : BookingStatus.rejected.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Student cancels a pending/accepted booking.
  Future<void> cancelBooking(String bookingId) {
    return _bookings.doc(bookingId).update({
      'status': BookingStatus.cancelled.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Marks an accepted booking completed (lesson done).
  /// Allowed for the tutor or an admin by firestore.rules.
  Future<void> completeBooking(String bookingId) {
    return _bookings.doc(bookingId).update({
      'status': BookingStatus.completed.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
