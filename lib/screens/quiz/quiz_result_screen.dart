import 'package:flutter/material.dart';

import '../../models/quiz_question.dart';
import '../../models/quiz_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';
import 'quiz_question_screen.dart';
import 'quiz_summary_screen.dart';

/// Prototype page 13.
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.session,
    required this.index,
    required this.selectedIndex,
    required this.correctSoFar,
    required this.answeredSoFar,
  });

  final QuizSession session;
  final int index;
  final int selectedIndex;
  final int correctSoFar;
  final int answeredSoFar;

  String get _praise {
    final ratio = correctSoFar / answeredSoFar;
    if (ratio == 1) return 'Great job!';
    if (ratio >= 0.6) return 'Good work!';
    return 'Keep learning!';
  }

  @override
  Widget build(BuildContext context) {
    final question = session.questions[index];
    final correct = selectedIndex == question.correctIndex;
    final shell = ShellScope.of(context);
    final isLast = session.isLast(index);

    return AppPage(
      title: 'Result',
      children: [
        Center(
          child: Text(correct ? '✅' : '❌', style: const TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 20),
        Text(
          correct ? 'Correct Answer' : 'Incorrect Answer',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          question.explanation,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.5),
        ),
        if (!correct) ...[
          const SizedBox(height: 12),
          Text(
            'Correct answer: ${QuizQuestion.letter(question.correctIndex)}. '
            '${question.correctOption}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.accent),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Score: $correctSoFar/$answeredSoFar – $_praise',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 28),
        if (!isLast)
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) =>
                    QuizQuestionScreen(session: session, index: index + 1),
              ),
            ),
            child: const Text('Next Question'),
          )
        else
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => QuizSummaryScreen(session: session),
              ),
            ),
            child: const Text('See Results'),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: shell.backToHome,
          child: const Text('Return to Dashboard'),
        ),
      ],
    );
  }
}
