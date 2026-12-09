import 'package:flutter/material.dart';

import '../data/learning_content.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';
import 'profile/progress_screen.dart';

/// Prototype page 4.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final shell = ShellScope.of(context);
    final tip = tipsOfTheDay[DateTime.now().day % tipsOfTheDay.length];

    return AppPage(
      title: 'Hello, ${app.firstName}!',
      titleAlign: TextAlign.start,
      children: [
        MenuCard(
          emoji: '🔍',
          title: 'Scan Message / Check Number',
          subtitle: 'Check if text or phone number is safe.',
          onTap: () => shell.goTo(AppTab.scan, resetTarget: true),
        ),
        MenuCard(
          emoji: '📚',
          title: 'Learn & Quiz',
          subtitle: 'Improve your scam awareness.',
          onTap: () => shell.goTo(AppTab.learn, resetTarget: true),
        ),
        MenuCard(
          emoji: '📊',
          title: 'Progress',
          subtitle: 'View your awareness score.',
          trailing: app.progress.hasStarted
              ? '${app.awarenessScore}/100'
              : 'Not started',
          onTap: () => shell.goTo(
            AppTab.profile,
            resetTarget: true,
            push: const ProgressScreen(),
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          accentBar: AppColors.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '💡  Tip of the day',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(height: 8),
              Text(tip, style: const TextStyle(fontSize: 14, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
