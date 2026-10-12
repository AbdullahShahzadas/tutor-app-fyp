import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'features/auth/role_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Needs google-services.json (Android) from the Firebase console
  // before the first run. See Milestone 2 notes.
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: TutorApp()));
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
