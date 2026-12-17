import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'features/auth/role_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Needs google-services.json in android/app/ (from the Firebase
  // console) before the first run. See WINDOWS_SETUP.md.
  // If it is missing, show setup instructions instead of crashing.
  var firebaseReady = true;
  try {
    await Firebase.initializeApp();
  } catch (_) {
    firebaseReady = false;
  }
  runApp(
    ProviderScope(
      child: firebaseReady ? const TutorApp() : const FirebaseSetupApp(),
    ),
  );
}

class TutorApp extends StatelessWidget {
  const TutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const RoleGate(),
    );
  }
}

/// Shown when Firebase is not configured yet (no google-services.json).
class FirebaseSetupApp extends StatelessWidget {
  const FirebaseSetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        appBar: AppBar(title: const Text(AppConstants.appName)),
        body: const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.settings_outlined, size: 56),
              SizedBox(height: 16),
              Text(
                'Firebase setup needed',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                '1. Create a Firebase project (console.firebase.google.com).\n'
                '2. Add an Android app with package name '
                'com.as3.tutorfinder.\n'
                '3. Download google-services.json into the android/app/ '
                'folder of this project.\n'
                '4. Enable Authentication (Email/Password), Cloud '
                'Firestore, and Storage.\n'
                '5. Deploy firestore.rules and storage.rules.\n'
                '6. Rebuild the app.\n\n'
                'Full steps are in WINDOWS_SETUP.md.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
