import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scam_app/data/quiz_bank.dart';
import 'package:smart_scam_app/models/awareness_progress.dart';
import 'package:smart_scam_app/models/quiz_question.dart';
import 'package:smart_scam_app/models/quiz_session.dart';
import 'package:smart_scam_app/models/scam_category.dart';

QuizAttempt _attempt(int correct, [int total = 8]) =>
    QuizAttempt(correct: correct, total: total, takenAt: DateTime(2026));

void main() {
  group('awareness progress', () {
    test('not started before the first quiz', () {
      const progress = AwarenessProgress();
      expect(progress.hasStarted, isFalse);
      expect(progress.awarenessScore, 0);
      expect(progress.level, AwarenessLevel.notStarted);
      expect(progress.changeSinceLastQuiz, isNull);
    });

    test('score is the latest quiz percentage', () {
      final progress =
          AwarenessProgress(quizAttempts: [_attempt(4), _attempt(7)]);
      expect(progress.awarenessScore, 88);
      expect(progress.bestScore, 88);
      expect(progress.level, AwarenessLevel.high);
      expect(progress.changeSinceLastQuiz, 38);
    });

    test('best score is kept after a worse attempt', () {
      final progress =
          AwarenessProgress(quizAttempts: [_attempt(8), _attempt(3)]);
      expect(progress.awarenessScore, 38);
      expect(progress.bestScore, 100);
      expect(progress.level, AwarenessLevel.low);
    });

    test('awareness levels', () {
      expect(AwarenessLevel.fromPercentage(80), AwarenessLevel.high);
      expect(AwarenessLevel.fromPercentage(79), AwarenessLevel.moderate);
      expect(AwarenessLevel.fromPercentage(50), AwarenessLevel.moderate);
      expect(AwarenessLevel.fromPercentage(49), AwarenessLevel.low);
    });

    test('survives a save and load', () {
      final progress = AwarenessProgress(
        quizAttempts: [_attempt(6)],
        lessonsViewed: {'banking', 'not-a-topic'},
        scans: 3,
      );
      final loaded = AwarenessProgress.fromJson(progress.toJson());
      expect(loaded.quizAttempts.single.percentage, 75);
      expect(loaded.lessonsViewed, {'banking'});
      expect(loaded.scans, 3);
    });
  });

  group('quiz bank', () {
    test('ids are unique and answers are valid', () {
      final ids = quizBank.map((q) => q.id).toSet();
      expect(ids.length, quizBank.length);
      for (final q in quizBank) {
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1),
            reason: q.id);
      }
    });

    test('every learning topic and every quiz theme has questions', () {
      for (final category in ScamCategory.values) {
        expect(quizBank.where((q) => q.category == category), isNotEmpty,
            reason: category.name);
      }
      for (final theme in QuizTheme.quizThemes) {
        expect(quizBank.where((q) => q.theme == theme), isNotEmpty,
            reason: theme.name);
      }
    });
  });

  group('quiz session', () {
    test('general quiz has one question for each of the 8 themes', () {
      final session = QuizSession.create(random: Random(1));
      expect(session.questions.length, QuizSession.length);
      expect(session.questions.map((q) => q.theme).toSet(),
          QuizTheme.quizThemes.toSet());
    });

    test('topic quiz starts with that topic and is topped up to 8', () {
      final session =
          QuizSession.create(category: ScamCategory.charity, random: Random(1));
      expect(session.questions.length, QuizSession.length);
      expect(session.questions.toSet().length, QuizSession.length);
      expect(session.questions.first.category, ScamCategory.charity);
    });

    test('prefers questions not yet answered correctly', () {
      final prize = quizBank.where((q) => q.theme == QuizTheme.prize).toList();
      final session = QuizSession.create(
        alreadyCorrect: {for (final q in prize.skip(1)) q.id},
        random: Random(1),
      );
      expect(session.questions, contains(prize.first));
    });
  });
}
