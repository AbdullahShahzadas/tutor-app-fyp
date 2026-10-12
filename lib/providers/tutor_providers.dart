import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tutor_profile.dart';
import '../repositories/tutor_repository.dart';

/// Shared TutorRepository for the whole app.
final tutorRepositoryProvider = Provider<TutorRepository>((ref) {
  return TutorRepository();
});

/// Loads one tutor's profile from Firestore, keyed by their UID.
///
/// Usage: `ref.watch(tutorProfileProvider(someUid))`
/// Handle loading / error / data with `.when(...)`.
/// After saving, call `ref.invalidate(tutorProfileProvider(uid))`
/// to reload the fresh profile.
final tutorProfileProvider =
    FutureProvider.family<TutorProfile?, String>((ref, uid) async {
  return ref.watch(tutorRepositoryProvider).getProfile(uid);
});
