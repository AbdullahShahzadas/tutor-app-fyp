import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_notification.dart';

/// In-app notifications (SRS FR-16). Read + mark-read only:
/// creation is reserved for Cloud Functions (firestore.rules),
/// see functions/index.js.
class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _notifications.where('userId', isEqualTo: userId).snapshots().map(
      (snap) {
        final list = snap.docs
            .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
            .toList();
        list.sort((a, b) => (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0)));
        return list;
      },
    );
  }

  Future<void> markRead(String notificationId) {
    return _notifications.doc(notificationId).update({'read': true});
  }
}
