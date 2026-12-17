import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/call_invite.dart';

/// Audio-call signaling (SRS FR-12) in the `calls` collection.
/// Phone numbers are never stored or shown; users only see names.
///
/// The audio transport (WebRTC/Agora SDK) plugs into [CallService]
/// once a provider is chosen; invite/accept/decline/end and the
/// privacy rules are complete here.
class CallRepository {
  CallRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _calls =>
      _firestore.collection('calls');

  /// Starts a call: creates a 'ringing' invite for the callee.
  Future<String> startCall({
    required String callerId,
    required String callerName,
    required String calleeId,
    required String calleeName,
  }) async {
    final doc = await _calls.add({
      'callerId': callerId,
      'callerName': callerName,
      'calleeId': calleeId,
      'calleeName': calleeName,
      'status': 'ringing',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Live status of one call (ringing/accepted/declined/ended).
  Stream<CallInvite?> watchCall(String callId) {
    return _calls.doc(callId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return CallInvite.fromMap(doc.id, data);
    });
  }

  /// Incoming ringing calls for this user (incoming-call banner).
  Stream<List<CallInvite>> watchIncomingCalls(String userId) {
    return _calls
        .where('calleeId', isEqualTo: userId)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CallInvite.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> setCallStatus(String callId, String status) {
    return _calls.doc(callId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
