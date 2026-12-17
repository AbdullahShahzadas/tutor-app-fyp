import 'package:cloud_firestore/cloud_firestore.dart';

/// Booking lifecycle (enforced again in firestore.rules):
/// pending -> accepted | rejected (tutor decision)
/// pending | accepted -> cancelled (student)
/// accepted -> completed (lesson done)
enum BookingStatus { pending, accepted, rejected, cancelled, completed }

BookingStatus parseBookingStatus(String? raw) {
  return BookingStatus.values.firstWhere(
    (status) => status.name == raw,
    orElse: () => BookingStatus.pending,
  );
}

/// A learning arrangement between one student and one tutor (SRS FR-13).
/// Stored in the Firestore `bookings` collection.
///
/// Field names match firestore.rules exactly: `price` (PKR, copied from
/// the tutor profile at booking time) and `topic` (what the student
/// wants to learn) are locked after creation.
class Booking {
  final String id;
  final String studentId;
  final String studentName;
  final String tutorId;
  final String tutorName;
  final String subject;
  final String topic;
  final double price;
  final String feeType;
  final DateTime? dateTime;
  final BookingStatus status;
  final String tutorNote;
  final String studentNote;
  final DateTime? createdAt;

  const Booking({
    required this.id,
    required this.studentId,
    this.studentName = '',
    required this.tutorId,
    this.tutorName = '',
    required this.subject,
    required this.topic,
    required this.price,
    this.feeType = 'perHour',
    this.dateTime,
    this.status = BookingStatus.pending,
    this.tutorNote = '',
    this.studentNote = '',
    this.createdAt,
  });

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      tutorId: map['tutorId'] as String? ?? '',
      tutorName: map['tutorName'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      topic: map['topic'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      feeType: map['feeType'] as String? ?? 'perHour',
      dateTime: (map['dateTime'] as Timestamp?)?.toDate(),
      status: parseBookingStatus(map['status'] as String?),
      tutorNote: map['tutorNote'] as String? ?? '',
      studentNote: map['studentNote'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'tutorId': tutorId,
      'tutorName': tutorName,
      'subject': subject,
      'topic': topic,
      'price': price,
      'feeType': feeType,
      if (dateTime != null) 'dateTime': Timestamp.fromDate(dateTime!),
      'status': BookingStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
