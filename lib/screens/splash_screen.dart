import 'package:flutter/material.dart';

import '../app_info.dart';
import '../services/share_receiver.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/common.dart';
import 'auth/login_screen.dart';
import 'main_shell.dart';

/// Prototype page 1. Skipped when the app was opened by sharing a message
/// and the user is already signed in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          ShareReceiver.instance.hasPending &&
          AppStateScope.read(context).hasSession) {
        _continue(context);
      }
    });
  }

  void _continue(BuildContext context) {
    final signedIn = AppStateScope.read(context).hasSession;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => signedIn ? const MainShell() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const AppLogo(size: 96),
                const SizedBox(height: 32),
                const Text(
                  'Smart Scam Detection &\nAwareness System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  AppInfo.tagline,
                  style: TextStyle(fontSize: 15, color: AppColors.accent),
                ),
                const Spacer(flex: 4),
                ElevatedButton(
                  onPressed: () => _continue(context),
                  child: const Text('Continue'),
                ),
                const SizedBox(height: 28),
                const Text(AppInfo.edition, style: noteStyle),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
