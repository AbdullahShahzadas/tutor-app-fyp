import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

/// Thin wrapper over FirebaseAuth + Firestore.
///
/// Responsibilities:
/// - register / log in / log out
/// - create the Firestore `users` document on sign-up
/// - load the user's role on sign-in
///
/// Role decisions happen here and in security rules / custom claims.
/// Widgets must never decide roles themselves.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Raw Firebase auth state (null = signed out).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Registers a new user. Only student/tutor can self-register;
  /// admin is granted server-side via custom claims, never here.
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    assert(role != UserRole.admin, 'Admin role cannot be self-assigned.');
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = credential.user!;
    await firebaseUser.updateDisplayName(displayName);

    final user = AppUser(
      uid: firebaseUser.uid,
      email: email,
      displayName: displayName,
      role: role,
    );
    // Server timestamp: never trust client clocks for security data.
    await _firestore.collection('users').doc(user.uid).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  /// Signs in and loads the user's profile (including role) from Firestore.
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc =
        await _firestore.collection('users').doc(credential.user!.uid).get();
    final data = doc.data();
    if (data == null) {
      throw StateError('User profile not found. Please contact support.');
    }
    return AppUser.fromMap(credential.user!.uid, data);
  }

  Future<void> signOut() => _auth.signOut();
}
