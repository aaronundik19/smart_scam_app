import 'package:flutter/material.dart';

import '../../data/learning_content.dart';
import '../../models/scam_category.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../quiz/quiz_intro_screen.dart';

/// Prototype page 10. Shows general tips, or tips for one scam type.
class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key, this.category});

  final ScamCategory? category;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final lesson = category == null ? null : lessons[category];
    final dos = lesson?.dos ?? generalDos;
    final donts = lesson?.donts ?? generalDonts;
    const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.bold);

    return AppPage(
      title: 'Safety Tips',
      children: [
        if (category != null) ...[
          Center(child: Pill('${category.emoji} ${category.title}')),
          const SizedBox(height: 20),
        ],
        Text("✅  Do's", style: heading.copyWith(color: AppColors.accent)),
        const SizedBox(height: 12),
        for (final tip in dos) TipTile(tip),
        const SizedBox(height: 16),
        Text("❌  Don'ts", style: heading.copyWith(color: AppColors.danger)),
        const SizedBox(height: 12),
        for (final tip in donts) TipTile(tip, barColor: AppColors.danger),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => QuizIntroScreen(category: category),
            ),
          ),
          child: const Text('Take a Quiz'),
        ),
      ],
    );
  }
}
