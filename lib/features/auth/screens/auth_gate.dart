import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../inspection/screens/scan_screen.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

/// Root-level switch between signed-out and signed-in state. Watches
/// AuthProvider so sign-in/sign-out just work — no manual Navigator calls
/// needed anywhere else in the app for entering or leaving the app shell.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.loading:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.signedOut:
        return const LoginScreen();
      case AuthStatus.signedIn:
        return const ScanScreen();
    }
  }
}
