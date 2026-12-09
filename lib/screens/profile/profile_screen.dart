import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../auth/login_screen.dart';
import 'about_screen.dart';
import 'privacy_screen.dart';
import 'progress_screen.dart';
import 'report_history_screen.dart';
import 'report_screen.dart';

/// Profile tab: account details and links to Progress, Report, About and
/// Privacy.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This clears your quiz answers, lessons and awareness score on this '
          'device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      AppStateScope.read(context).resetProgress();
    }
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    await AppStateScope.read(context).logout();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.user;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: 'Profile',
      children: [
        Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.accent,
            child: Text(
              app.displayName.characters.first.toUpperCase(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.onAccent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          app.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          user == null
              ? 'Guest mode · progress saved on this device'
              : [user.email, if (user.studentId != null) user.studentId].join(' · '),
          textAlign: TextAlign.center,
          style: noteStyle,
        ),
        const SizedBox(height: 24),
        MenuCard(
          emoji: '📊',
          title: 'Awareness Progress',
          subtitle: 'Your score and how to improve it.',
          trailing: app.progress.hasStarted
              ? '${app.awarenessScore}/100'
              : 'Not started',
          onTap: () => open(const ProgressScreen()),
        ),
        MenuCard(
          emoji: '🚨',
          title: 'Report a Scam',
          subtitle: 'Report scams and see your reports.',
          onTap: () => open(const ReportScreen()),
        ),
        MenuCard(
          emoji: '🗂️',
          title: 'Report History',
          subtitle: 'Your reports and their status.',
          trailing: '${app.reports.length}',
          onTap: () => open(const ReportHistoryScreen()),
        ),
        MenuCard(
          emoji: 'ℹ️',
          title: 'About the App',
          subtitle: 'What this app does and who made it.',
          onTap: () => open(const AboutScreen()),
        ),
        MenuCard(
          emoji: '🔒',
          title: 'Privacy & Contact',
          subtitle: 'How your data is handled.',
          onTap: () => open(const PrivacyScreen()),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _confirmReset(context),
          child: const Text('Reset My Progress'),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => _logout(context),
            child: Text(app.isGuest ? 'Exit Guest Mode' : 'Log Out'),
          ),
        ),
      ],
    );
  }
}
