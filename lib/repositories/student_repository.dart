import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_profile.dart';

/// Student learning requirements (SRS FR-02) in `studentProfiles`,
/// keyed by the student's UID. Only the owner (and admins) can read.
class StudentRepository {
  StudentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('studentProfiles');

  Future<StudentProfile?> getProfile(String uid) async {
    final doc = await _profiles.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return StudentProfile.fromMap(uid, data);
  }

  Future<void> saveProfile(String uid, StudentProfile profile) {
    return _profiles.doc(uid).set(
      {
        ...profile.toMap(),
        'userId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
