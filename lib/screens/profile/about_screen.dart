import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../widgets/common.dart';
import 'privacy_screen.dart';

/// Prototype page 15.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 15, height: 1.5);
    const bold = TextStyle(fontWeight: FontWeight.bold);

    return AppPage(
      title: 'About the App',
      children: [
        const Text.rich(
          TextSpan(children: [
            TextSpan(text: AppInfo.appName, style: bold),
            TextSpan(
              text: ' helps users identify scam messages and build safer '
                  'digital habits.',
            ),
          ]),
          style: body,
        ),
        const SizedBox(height: 16),
        const Text(
          'This application uses pattern recognition in English and Malay to '
          'detect common scam indicators in text messages and phone numbers, '
          'explains why something looks risky, and provides educational '
          'resources and quizzes to improve user awareness.',
          style: body,
        ),
        const SizedBox(height: 20),
        const Text('Developed for FYP', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const Text(AppInfo.university, style: body),
        const SizedBox(height: 12),
        const Text('Developer', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const Text(AppInfo.developer, style: body),
        const SizedBox(height: 12),
        const Text('Contact:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const Text(AppInfo.supportEmail, style: body),
        const SizedBox(height: 12),
        const Text('Version ${AppInfo.version}', style: noteStyle),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()),
          ),
          child: const Text('Next'),
        ),
      ],
    );
  }
}
