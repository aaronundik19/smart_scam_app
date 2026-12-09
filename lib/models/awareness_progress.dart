import 'dart:math';

import 'scam_category.dart';

class QuizAnswer {
  const QuizAnswer({
    required this.questionId,
    required this.correct,
    required this.answeredAt,
  });

  factory QuizAnswer.fromJson(Map<String, dynamic> json) => QuizAnswer(
        questionId: json['q'] as String,
        correct: json['c'] as bool,
        answeredAt: DateTime.parse(json['t'] as String),
      );

  final String questionId;
  final bool correct;
  final DateTime answeredAt;

  Map<String, dynamic> toJson() => {
        'q': questionId,
        'c': correct,
        't': answeredAt.toIso8601String(),
      };
}

/// One completed quiz ("SaveQuizProgress").
class QuizAttempt {
  const QuizAttempt({
    required this.correct,
    required this.total,
    required this.takenAt,
  });

  factory QuizAttempt.fromJson(Map<String, dynamic> json) => QuizAttempt(
        correct: json['c'] as int,
        total: json['n'] as int,
        takenAt: DateTime.parse(json['t'] as String),
      );

  final int correct;
  final int total;
  final DateTime takenAt;

  /// "quiz_percentage".
  int get percentage => total == 0 ? 0 : (correct * 100 / total).round();

  Map<String, dynamic> toJson() => {
        'c': correct,
        'n': total,
        't': takenAt.toIso8601String(),
      };
}

/// "awareness_level".
enum AwarenessLevel {
  notStarted('Not Started'),
  low('Low Awareness'),
  moderate('Moderate Awareness'),
  high('High Awareness');

  const AwarenessLevel(this.label);

  final String label;

  static AwarenessLevel fromPercentage(int percentage) => percentage >= 80
      ? high
      : percentage >= 50
          ? moderate
          : low;

  /// "awareness recommendation" on the progress screen.
  String get recommendation => switch (this) {
        notStarted => 'Take the quiz to measure your scam awareness.',
        low => 'Review the lessons in Learn, then retake the quiz.',
        moderate => 'Good start. Review the topics you missed and try again.',
        high => 'Great awareness. Keep practising and help friends spot '
            'scams.',
      };
}

class AwarenessProgress {
  const AwarenessProgress({
    this.answers = const [],
    this.quizAttempts = const [],
    this.lessonsViewed = const {},
    this.scans = 0,
  });

  factory AwarenessProgress.fromJson(Map<String, dynamic> json) {
    final validLessons = ScamCategory.values.map((c) => c.name).toSet();
    return AwarenessProgress(
      answers: [
        for (final a in (json['answers'] as List? ?? const []))
          QuizAnswer.fromJson(Map<String, dynamic>.from(a as Map)),
      ],
      quizAttempts: [
        for (final a in (json['attempts'] as List? ?? const []))
          QuizAttempt.fromJson(Map<String, dynamic>.from(a as Map)),
      ],
      lessonsViewed: {
        for (final l in (json['lessons'] as List? ?? const []))
          if (validLessons.contains(l)) l as String,
      },
      scans: json['scans'] as int? ?? 0,
    );
  }

  /// Only the most recent answers and attempts are kept on the device.
  static const maxStored = 200;

  /// Individual answers, used to prefer questions not yet answered
  /// correctly.
  final List<QuizAnswer> answers;
  final List<QuizAttempt> quizAttempts;

  /// [ScamCategory.name]s of lessons the user has opened.
  final Set<String> lessonsViewed;

  /// Number of message scans and phone number checks.
  final int scans;

  bool get hasStarted => quizAttempts.isNotEmpty;

  QuizAttempt? get latestAttempt => hasStarted ? quizAttempts.last : null;

  /// "awareness_score": the latest quiz percentage, or 0 before the first
  /// quiz.
  int get awarenessScore => latestAttempt?.percentage ?? 0;

  /// "best_score".
  int get bestScore =>
      quizAttempts.fold(0, (best, a) => max(best, a.percentage));

  AwarenessLevel get level => hasStarted
      ? AwarenessLevel.fromPercentage(awarenessScore)
      : AwarenessLevel.notStarted;

  /// Percentage points gained (or lost) since the previous quiz; `null`
  /// before the second quiz.
  int? get changeSinceLastQuiz => quizAttempts.length < 2
      ? null
      : awarenessScore - quizAttempts[quizAttempts.length - 2].percentage;

  Set<String> get correctlyAnsweredIds =>
      {for (final a in answers) if (a.correct) a.questionId};

  AwarenessProgress copyWith({
    List<QuizAnswer>? answers,
    List<QuizAttempt>? quizAttempts,
    Set<String>? lessonsViewed,
    int? scans,
  }) {
    List<T> recent<T>(List<T> list) => list.length > maxStored
        ? list.sublist(list.length - maxStored)
        : list;
    return AwarenessProgress(
      answers: recent(answers ?? this.answers),
      quizAttempts: recent(quizAttempts ?? this.quizAttempts),
      lessonsViewed: lessonsViewed ?? this.lessonsViewed,
      scans: scans ?? this.scans,
    );
  }

  Map<String, dynamic> toJson() => {
        'answers': [for (final a in answers) a.toJson()],
        'attempts': [for (final a in quizAttempts) a.toJson()],
        'lessons': lessonsViewed.toList(),
        'scans': scans,
      };
}
