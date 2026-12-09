import 'package:flutter/material.dart';

import '../../models/quiz_question.dart';
import '../../models/quiz_session.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'quiz_result_screen.dart';

/// Prototype page 12.
class QuizQuestionScreen extends StatefulWidget {
  const QuizQuestionScreen({
    super.key,
    required this.session,
    required this.index,
  });

  final QuizSession session;
  final int index;

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  bool _answered = false;

  void _answer(QuizQuestion question, int selected) {
    if (_answered) return;
    _answered = true;
    final correct = selected == question.correctIndex;
    final session = widget.session;
    final app = AppStateScope.read(context);
    session.recordAnswer(isCorrect: correct);
    app.recordAnswer(question, correct: correct);
    if (session.isComplete) {
      app.recordQuizAttempt(
        correct: session.correct,
        total: session.questions.length,
      );
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          session: widget.session,
          index: widget.index,
          selectedIndex: selected,
          correctSoFar: widget.session.correct,
          answeredSoFar: widget.session.answered,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final question = session.questions[widget.index];
    return AppPage(
      title: 'Quick Awareness Quiz',
      children: [
        Text(
          'Question ${widget.index + 1} of ${session.questions.length}',
          textAlign: TextAlign.center,
          style: noteStyle,
        ),
        const SizedBox(height: 16),
        Text(
          question.question,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              borderColor: AppColors.cardBorder,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () => _answer(question, i),
              child: Text(
                '${QuizQuestion.letter(i)}. ${question.options[i]}',
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
          ),
      ],
    );
  }
}
