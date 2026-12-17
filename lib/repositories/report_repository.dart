import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report.dart';

/// User reports (SRS FR-17) and admin triage (FR-18) in `reports`.
class ReportRepository {
  ReportRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  /// Files a report. Always starts as 'open' (enforced by rules).
  Future<void> fileReport({
    required String reporterId,
    required String reportedUserId,
    required String reportedName,
    required String reason,
  }) {
    return _reports.add({
      'reporterId': reporterId,
      'reportedUserId': reportedUserId,
      'reportedName': reportedName,
      'reason': reason,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin: all reports, open ones first.
  Stream<List<UserReport>> watchReports() {
    return _reports.snapshots().map((snap) {
      final list = snap.docs
          .map((doc) => UserReport.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) {
        if (a.status == 'open' && b.status != 'open') return -1;
        if (a.status != 'open' && b.status == 'open') return 1;
        return (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0));
      });
      return list;
    });
  }

  /// Admin: mark a report reviewed or dismissed.
  Future<void> setReportStatus(String reportId, String status) {
    return _reports.doc(reportId).update({'status': status});
  }
}
