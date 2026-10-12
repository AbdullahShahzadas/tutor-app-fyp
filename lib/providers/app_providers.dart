import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Shared AuthService instance for the whole app.
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// The signed-in app user (with role). Null means not signed in.
/// Set after login/register; cleared on logout.
final currentUserProvider = StateProvider<AppUser?>((ref) => null);

/// App name shown on the home screen. A tiny example of shared state:
/// any widget can watch this and rebuilds automatically when it changes.
final appNameProvider = Provider<String>((ref) => 'Tutor App');
