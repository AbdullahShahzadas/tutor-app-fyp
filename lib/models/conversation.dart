import 'package:cloud_firestore/cloud_firestore.dart';

/// A direct-message thread between one student and one tutor (SRS FR-11).
/// Stored in `conversations`; messages live in its `messages`
/// subcollection. Document ID is deterministic: `<studentId>_<tutorId>`,
/// so opening a chat twice never creates duplicates.
class Conversation {
  final String id;
  final String studentId;
  final String studentName;
  final String tutorId;
  final String tutorName;
  final String lastMessage;
  final DateTime? updatedAt;

  const Conversation({
    required this.id,
    required this.studentId,
    this.studentName = '',
    required this.tutorId,
    this.tutorName = '',
    this.lastMessage = '',
    this.updatedAt,
  });

  static String idFor(String studentId, String tutorId) =>
      '${studentId}_$tutorId';

  factory Conversation.fromMap(String id, Map<String, dynamic> map) {
    return Conversation(
      id: id,
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      tutorId: map['tutorId'] as String? ?? '',
      tutorName: map['tutorName'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// One message inside a conversation.
class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessage(
      id: id,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
