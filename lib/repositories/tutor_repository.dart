import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/tutor_profile.dart';

/// Reads and writes tutor profiles in the Firestore `tutorProfiles`
/// collection. One document per tutor, keyed by the tutor's UID.
///
/// Defense in depth: every write targets ONLY the tutor's own document —
/// callers must pass the signed-in user's UID. Firestore security rules
/// enforce the same check server-side, so even a tampered app cannot
/// write another tutor's profile.
class TutorRepository {
  TutorRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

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
  /// - `tutorCode` (@TutorID handle, FR-10) is generated once and kept.
  Future<void> saveProfile(String uid, TutorProfile profile) async {
    final doc = _profiles.doc(uid);
    final existing = await doc.get();
    final previousStatus =
        existing.data()?['verificationStatus'] as String? ?? 'pending';
    final previousCode = existing.data()?['tutorCode'] as String?;

    await doc.set(
      {
        ...profile.toMap(),
        // Force the security-sensitive fields, ignoring client values:
        'userId': uid,
        'verificationStatus': previousStatus,
        'tutorCode': (previousCode != null && previousCode.isNotEmpty)
            ? previousCode
            : TutorProfile.codeForUid(uid),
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

  /// Live stream of approved tutors for search (FR-06).
  /// Only approved profiles are readable by students (firestore.rules).
  /// Subject/city/fee filtering happens in [filterTutors] so the query
  /// stays simple and works without extra composite indexes.
  Stream<List<TutorProfile>> watchApprovedTutors() {
    return _profiles
        .where('verificationStatus', isEqualTo: 'approved')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TutorProfile.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Finds an approved tutor by their @TutorID code (FR-10),
  /// e.g. "T1024" (the leading @ is optional).
  Future<TutorProfile?> findByTutorCode(String code) async {
    final normalized = code.replaceAll('@', '').trim().toUpperCase();
    final snap = await _profiles
        .where('tutorCode', isEqualTo: normalized)
        .where('verificationStatus', isEqualTo: 'approved')
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final doc = snap.docs.first;
    return TutorProfile.fromMap(doc.id, doc.data());
  }

  /// Admin: every profile waiting for a verification decision (FR-05).
  Stream<List<TutorProfile>> watchPendingVerification() {
    return _profiles
        .where('verificationStatus',
            whereIn: ['pending', 'resubmission'])
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TutorProfile.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Admin decision on a tutor's documents (FR-05).
  /// [status] is 'approved', 'rejected', or 'resubmission'.
  /// Firestore rules only allow this write for admins.
  Future<void> setVerificationStatus(String tutorId, String status) {
    return _profiles.doc(tutorId).update({
      'verificationStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Uploads qualification evidence (degree photo/scan) to Firebase
  /// Storage under qualificationDocs/`<uid>`/ and returns its download
  /// URL (FR-04). Storage rules only let a tutor write their own folder.
  Future<String> uploadEvidence(String uid, File file) async {
    final name =
        '${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}';
    final ref = _storage.ref('qualificationDocs/$uid/$name');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}

/// Pure search filter (FR-06), kept separate so it is unit-testable.
/// Empty/null filter values mean "no filter".
List<TutorProfile> filterTutors(
  List<TutorProfile> tutors, {
  String query = '',
  String? subject,
  String? city,
  TeachingMode? mode,
  double? maxFee,
  bool verifiedOnly = false,
}) {
  final q = query.trim().toLowerCase();
  return tutors.where((tutor) {
    if (verifiedOnly && !tutor.isVerified) return false;
    if (subject != null &&
        !tutor.subjects
            .any((s) => s.toLowerCase() == subject.toLowerCase())) {
      return false;
    }
    if (city != null &&
        city != 'Online only' &&
        tutor.city.toLowerCase() != city.toLowerCase()) {
      return false;
    }
    if (mode != null &&
        tutor.teachingMode != TeachingMode.both &&
        tutor.teachingMode != mode) {
      return false;
    }
    if (maxFee != null &&
        tutor.feeType != FeeType.negotiable &&
        tutor.feeAmount > maxFee) {
      return false;
    }
    if (q.isNotEmpty) {
      final haystack = [
        tutor.displayName,
        tutor.bio,
        tutor.city,
        ...tutor.subjects,
        ...tutor.topics,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    return true;
  }).toList()
    ..sort((a, b) => b.ratingAverage.compareTo(a.ratingAverage));
}
