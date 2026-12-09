import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'message_detector_screen.dart';
import 'phone_checker_screen.dart';

/// Prototype page 5.
class DetectionModeScreen extends StatelessWidget {
  const DetectionModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: 'Select Detection Mode',
      children: [
        _ModeCard(
          emoji: '💬',
          label: 'Scan a Message',
          onTap: () => open(const MessageDetectorScreen()),
        ),
        const SizedBox(height: 20),
        _ModeCard(
          emoji: '📞',
          label: 'Check a Phone Number',
          onTap: () => open(const PhoneCheckerScreen()),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: AppColors.accent.withValues(alpha: 0.6),
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 44)),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
