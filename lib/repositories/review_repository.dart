import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

/// Post-session reviews (SRS FR-17) in the `reviews` collection.
/// One review per booking; the document ID is the booking ID, which
/// makes double-reviewing the same lesson impossible.
class ReviewRepository {
  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('reviews');

  Future<void> addReview(Review review) {
    return _reviews.doc(review.bookingId).set({
      'bookingId': review.bookingId,
      'studentId': review.studentId,
      'studentName': review.studentName,
      'tutorId': review.tutorId,
      'rating': review.rating,
      'comment': review.comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Reviews shown on a tutor's public profile, newest first.
  Stream<List<Review>> watchTutorReviews(String tutorId) {
    return _reviews.where('tutorId', isEqualTo: tutorId).snapshots().map(
      (snap) {
        final list =
            snap.docs.map((doc) => Review.fromMap(doc.id, doc.data())).toList();
        list.sort((a, b) => (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0)));
        return list;
      },
    );
  }
}
