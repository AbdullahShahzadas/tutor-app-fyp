import 'package:cloud_firestore/cloud_firestore.dart';

/// A user report about suspicious or inappropriate behaviour (FR-17).
/// Stored in `reports`; only admins can read/triage them (FR-18).
class UserReport {
  final String id;
  final String reporterId;
  final String reportedUserId;
  final String reportedName;
  final String reason;
  final String status; // open | reviewed | dismissed
  final DateTime? createdAt;

  const UserReport({
    required this.id,
    required this.reporterId,
    required this.reportedUserId,
    this.reportedName = '',
    required this.reason,
    this.status = 'open',
    this.createdAt,
  });

  factory UserReport.fromMap(String id, Map<String, dynamic> map) {
    return UserReport(
      id: id,
      reporterId: map['reporterId'] as String? ?? '',
      reportedUserId: map['reportedUserId'] as String? ?? '',
      reportedName: map['reportedName'] as String? ?? '',
      reason: map['reason'] as String? ?? '',
      status: map['status'] as String? ?? 'open',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
