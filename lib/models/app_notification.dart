import 'package:cloud_firestore/cloud_firestore.dart';

/// An in-app notification (SRS FR-16): booking changes, messages,
/// verification updates, payment status.
///
/// Stored in `notifications`. Clients can never create these —
/// firestore.rules only allows Cloud Functions (see functions/index.js),
/// so nobody can fake a "booking accepted" alert.
class AppNotification {
  final String id;
  final String userId;
  final String type; // booking | message | verification | payment | call
  final String title;
  final String body;
  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.read = false,
    this.createdAt,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      userId: map['userId'] as String? ?? '',
      type: map['type'] as String? ?? '',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      read: map['read'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
