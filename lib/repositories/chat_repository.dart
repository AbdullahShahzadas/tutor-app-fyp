import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conversation.dart';

/// Direct messaging between a student and a tutor (SRS FR-11).
/// Conversations live in `conversations`, messages in the
/// `messages` subcollection of each conversation.
class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _conversations =>
      _firestore.collection('conversations');

  /// Opens (or creates) the thread between this student and tutor and
  /// returns its ID. The ID is deterministic, so no duplicates.
  Future<String> openConversation({
    required String studentId,
    required String studentName,
    required String tutorId,
    required String tutorName,
  }) async {
    final id = Conversation.idFor(studentId, tutorId);
    final doc = _conversations.doc(id);
    final existing = await doc.get();
    if (!existing.exists) {
      await doc.set({
        'studentId': studentId,
        'studentName': studentName,
        'tutorId': tutorId,
        'tutorName': tutorName,
        'participants': [studentId, tutorId],
        'lastMessage': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return id;
  }

  /// All conversations the user takes part in, most recent first.
  Stream<List<Conversation>> watchConversations(String userId) {
    return _conversations
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => Conversation.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => (b.updatedAt ?? DateTime(0))
          .compareTo(a.updatedAt ?? DateTime(0)));
      return list;
    });
  }

  /// Messages in one conversation, oldest first.
  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChatMessage.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Sends a message and updates the conversation preview.
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final conversation = _conversations.doc(conversationId);
    await conversation.collection('messages').add({
      'senderId': senderId,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await conversation.update({
      'lastMessage': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
