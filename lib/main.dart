import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:login_rive_animation/screens/login_screen.dart';

import 'firebase_options.dart';
<<<<<<< HEAD
import 'theme/app_theme.dart';
=======
>>>>>>> parent of void c43a212 (merge: preserve local robot and product implementation)

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    return MaterialApp(
      theme: AppTheme.dark,
=======
    return const MaterialApp(
>>>>>>> parent of c43a212 (merge: preserve local robot and product implementation)
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
