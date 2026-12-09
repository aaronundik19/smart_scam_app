import 'package:flutter/material.dart';

import 'app_info.dart';
import 'screens/splash_screen.dart';
import 'services/share_receiver.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final appState =
        await AppState.load().timeout(const Duration(seconds: 10));
    await ShareReceiver.instance.init();
    runApp(SmartScamApp(appState: appState));
  } catch (error) {
    // Without this, a start-up error leaves Android's launch screen up
    // forever. Show it instead so it can be reported.
    runApp(StartupErrorApp(error: error));
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SelectableText(
              'The app could not start. Please send this message to the '
              'developer:\n\n$error',
            ),
          ),
        ),
      ),
    );
  }
}

class SmartScamApp extends StatelessWidget {
  const SmartScamApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: appState,
      child: MaterialApp(
        title: AppInfo.appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
