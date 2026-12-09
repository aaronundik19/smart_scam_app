import 'dart:math';

import '../data/quiz_bank.dart';
import 'quiz_question.dart';
import 'scam_category.dart';

/// One run through the awareness quiz ("StartAwarenessQuiz").
class QuizSession {
  QuizSession(this.questions);

  /// The general quiz has one question per [QuizTheme.quizThemes] topic. A
  /// topic quiz (from a lesson) uses that topic's questions, topped up with
  /// general ones. Questions not yet answered correctly come first.
  factory QuizSession.create({
    ScamCategory? category,
    Set<String> alreadyCorrect = const {},
    List<QuizQuestion> bank = quizBank,
    Random? random,
  }) {
    final rng = random ?? Random();

    List<QuizQuestion> ordered(Iterable<QuizQuestion> pool) {
      final fresh = [
        for (final q in pool)
          if (!alreadyCorrect.contains(q.id)) q,
      ]..shuffle(rng);
      final seen = [
        for (final q in pool)
          if (alreadyCorrect.contains(q.id)) q,
      ]..shuffle(rng);
      return [...fresh, ...seen];
    }

    final general = <QuizQuestion>[
      for (final theme in QuizTheme.quizThemes)
        ...ordered(bank.where((q) => q.theme == theme)).take(1),
    ];
    if (category == null) return QuizSession(general..shuffle(rng));

    final selected =
        ordered(bank.where((q) => q.category == category)).take(length).toList();
    for (final q in general) {
      if (selected.length == length) break;
      if (!selected.contains(q)) selected.add(q);
    }
    return QuizSession(selected);
  }

  /// "TOTAL_QUESTIONS".
  static const length = 8;

  final List<QuizQuestion> questions;
  int correct = 0;
  int answered = 0;

  void recordAnswer({required bool isCorrect}) {
    answered++;
    if (isCorrect) correct++;
  }

  bool isLast(int index) => index >= questions.length - 1;

  bool get isComplete => answered >= questions.length;
}
