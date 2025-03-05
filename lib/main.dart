import 'package:appmgr_dashboard/admin_dashboard.dart';
import 'package:appmgr_dashboard/auth/login_screen.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth/firebase_options.dart'; // Ensure this file exists

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options:
        DefaultFirebaseOptions
            .currentPlatform, // Uses generated Firebase config
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Hub Admin',
      theme: AppTheme.lightTheme(), // Use light theme by default
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system, // Or ThemeMode.dark/light
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Wrapper to check auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          // User is authenticated, show AdminDashboard
          return AdminDashboard();
        } else {
          // User is not authenticated, show LoginScreen
          return LoginScreen();
        }
      },
    );
  }
}
