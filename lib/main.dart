import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:password_manager_app/screens/vault_lock_screen.dart';
import 'package:password_manager_app/screens/splash_screen.dart';
import 'package:password_manager_app/screens/welcome_screen.dart';
import 'package:password_manager_app/screens/login_screen.dart';
import 'package:password_manager_app/screens/register_screen.dart';
import 'package:password_manager_app/screens/dashboard_screen.dart';
import 'package:password_manager_app/screens/generator_screen.dart';
import 'package:password_manager_app/screens/history_screen.dart';
import 'package:password_manager_app/screens/profile_screen.dart';

import 'package:password_manager_app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const PasswordManagerApp());
}

class PasswordManagerApp extends StatelessWidget {
  const PasswordManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Password Manager',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/generator': (context) => const GeneratorScreen(),
        '/history': (context) => const HistoryScreen(),
        '/vault': (context) => const VaultLockScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
