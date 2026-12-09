import 'package:flutter/material.dart';

import '../../models/quiz_session.dart';
import '../../models/scam_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'quiz_question_screen.dart';

/// Prototype page 11.
class QuizIntroScreen extends StatelessWidget {
  const QuizIntroScreen({super.key, this.category});

  /// Limits the quiz to one scam type; `null` mixes all topics.
  final ScamCategory? category;

  void _start(BuildContext context) {
    final app = AppStateScope.read(context);
    final session = QuizSession.create(
      category: category,
      alreadyCorrect: app.progress.correctlyAnsweredIds,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizQuestionScreen(session: session, index: 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    return AppPage(
      title: 'Quiz Time!',
      children: [
        const Center(child: Text('🎯', style: TextStyle(fontSize: 64))),
        const SizedBox(height: 24),
        const Text(
          'Test your scam awareness and earn points!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, height: 1.4),
        ),
        const SizedBox(height: 16),
        const Text(
          'Answer questions about common scam scenarios and learn how to '
          'protect yourself online.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        if (category != null) ...[
          const SizedBox(height: 16),
          Center(child: Pill('Topic: ${category.emoji} ${category.label}')),
        ],
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => _start(context),
          child: const Text('Start Quiz'),
        ),
        const SizedBox(height: 12),
        const Text(
          '${QuizSession.length} questions · Your awareness score is the '
          'percentage you get right',
          textAlign: TextAlign.center,
          style: noteStyle,
        ),
      ],
    );
  }
}
