import 'package:cloud_firestore/cloud_firestore.dart';

/// In-app audio call signaling (SRS FR-12).
///
/// A call starts as a document in `calls`: the caller creates it with
/// status 'ringing', the callee accepts/declines, either side ends it.
/// Personal phone numbers are never shown to the other party.
///
/// The audio itself needs a calling SDK (WebRTC/Agora) plugged into
/// CallService; this model + the call screen handle the full
/// invite/accept/decline/end flow and privacy rules.
class CallInvite {
  final String id;
  final String callerId;
  final String callerName;
  final String calleeId;
  final String calleeName;
  final String status; // ringing | accepted | declined | ended | missed
  final DateTime? createdAt;

  const CallInvite({
    required this.id,
    required this.callerId,
    this.callerName = '',
    required this.calleeId,
    this.calleeName = '',
    this.status = 'ringing',
    this.createdAt,
  });

  factory CallInvite.fromMap(String id, Map<String, dynamic> map) {
    return CallInvite(
      id: id,
      callerId: map['callerId'] as String? ?? '',
      callerName: map['callerName'] as String? ?? '',
      calleeId: map['calleeId'] as String? ?? '',
      calleeName: map['calleeName'] as String? ?? '',
      status: map['status'] as String? ?? 'ringing',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
