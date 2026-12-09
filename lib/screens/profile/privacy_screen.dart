import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';

/// Prototype page 16. The policy text matches what this version does: all
/// data stays on the device. Update it if you add Firebase.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 15, height: 1.5);
    const bold = TextStyle(fontWeight: FontWeight.bold);

    return AppPage(
      title: 'Privacy & Contact',
      children: [
        const SectionHeading('Privacy Policy'),
        const Text(
          'Scanned messages, screenshots and phone numbers are checked on your '
          'phone. They are never saved or sent to any server. Screenshots are '
          'read with on-device text recognition. Detection uses a local demo '
          'database.',
          style: body,
        ),
        const SizedBox(height: 12),
        const Text(
          'Your account details, quiz scores and the reports you choose to '
          'submit (sender, message and reasons) are stored only on this '
          'device. We do not collect or share any personal information or '
          'message content.',
          style: body,
        ),
        const SizedBox(height: 24),
        const SectionHeading('Contact Us'),
        const Text('For questions, feedback, or support:', style: body),
        const SizedBox(height: 4),
        const Text.rich(
          TextSpan(children: [
            TextSpan(text: 'Email: ', style: bold),
            TextSpan(text: AppInfo.supportEmail),
          ]),
          style: body,
        ),
        const Text.rich(
          TextSpan(children: [
            TextSpan(text: 'Website: ', style: bold),
            TextSpan(text: AppInfo.website),
          ]),
          style: body,
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: ShellScope.of(context).backToHome,
          child: const Text('Back to Home'),
        ),
      ],
    );
  }
}
