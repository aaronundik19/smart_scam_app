import 'package:flutter/material.dart';

import '../../models/awareness_progress.dart';
import '../../models/quiz_session.dart';
import '../../widgets/common.dart';
import '../../widgets/score_ring.dart';
import '../main_shell.dart';
import '../profile/progress_screen.dart';
import 'quiz_intro_screen.dart';

/// End of the awareness quiz: percentage, correct answers and awareness level.
class QuizSummaryScreen extends StatelessWidget {
  const QuizSummaryScreen({super.key, required this.session});

  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final total = session.questions.length;
    final attempt = QuizAttempt(
      correct: session.correct,
      total: total,
      takenAt: DateTime.now(),
    );
    final level = AwarenessLevel.fromPercentage(attempt.percentage);
    final shell = ShellScope.of(context);

    return AppPage(
      title: 'Quiz Complete',
      children: [
        Center(child: ScoreRing(score: attempt.percentage)),
        const SizedBox(height: 16),
        Text(
          '${session.correct} of $total correct',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          level.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: levelColor(level),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          level.recommendation,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const QuizIntroScreen()),
          ),
          child: const Text('Retake Quiz'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => shell.goTo(
            AppTab.profile,
            resetCurrent: true,
            resetTarget: true,
            push: const ProgressScreen(),
          ),
          child: const Text('View Scores'),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => shell.goTo(
              AppTab.learn,
              resetCurrent: true,
              resetTarget: true,
            ),
            child: const Text('Return to Learning'),
          ),
        ),
      ],
    );
  }
}
