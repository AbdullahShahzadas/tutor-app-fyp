import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tutor_profile.dart';

/// Reads and writes tutor profiles in the Firestore `tutorProfiles`
/// collection. One document per tutor, keyed by the tutor's UID.
///
/// Defense in depth: every write targets ONLY the tutor's own document —
/// callers must pass the signed-in user's UID. Firestore security rules
/// enforce the same check server-side, so even a tampered app cannot
/// write another tutor's profile.
class TutorRepository {
  TutorRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String collectionName = 'tutorProfiles';

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection(collectionName);

  /// Saves the tutor's own profile (creates it the first time).
  ///
  /// Security notes:
  /// - `createdAt` / `updatedAt` always come from the server clock;
  ///   the phone's clock is never trusted.
  /// - `verificationStatus` is never trusted from the client. New
  ///   profiles start as 'pending'; re-saves keep whatever status an
  ///   admin already set, so a tutor can never approve themselves.
  Future<void> saveProfile(String uid, TutorProfile profile) async {
    final doc = _profiles.doc(uid);
    final existing = await doc.get();
    final previousStatus =
        existing.data()?['verificationStatus'] as String? ?? 'pending';

    await doc.set(
      {
        ...profile.toMap(),
        // Force the security-sensitive fields, ignoring client values:
        'userId': uid,
        'verificationStatus': previousStatus,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Loads a tutor's profile, or null when the tutor has none yet.
  Future<TutorProfile?> getProfile(String uid) async {
    final doc = await _profiles.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return TutorProfile.fromMap(uid, data);
  }
}
