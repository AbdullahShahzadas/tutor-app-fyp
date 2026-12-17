import 'package:cloud_firestore/cloud_firestore.dart';

/// A post-session review from a student about a tutor (SRS FR-17).
/// Stored in the Firestore `reviews` collection, one per booking.
class Review {
  final String id;
  final String bookingId;
  final String studentId;
  final String studentName;
  final String tutorId;
  final int rating; // 1..5
  final String comment;
  final DateTime? createdAt;

  const Review({
    required this.id,
    required this.bookingId,
    required this.studentId,
    this.studentName = '',
    required this.tutorId,
    required this.rating,
    this.comment = '',
    this.createdAt,
  });

  factory Review.fromMap(String id, Map<String, dynamic> map) {
    return Review(
      id: id,
      bookingId: map['bookingId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      tutorId: map['tutorId'] as String? ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
