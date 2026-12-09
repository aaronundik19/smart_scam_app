import 'scam_category.dart';

/// The eight topics of the general awareness quiz ("LOAD 8 questions
/// about ...").
enum QuizTheme {
  prize('Prize scams'),
  otp('OTP protection'),
  urgency('Urgency tactics'),
  parcel('Parcel delivery scams'),
  job('Job offer scams'),
  bankMessage('Suspicious bank messages'),
  shortLink('Shortened links'),
  reporting('Responsible scam reporting'),

  /// Used only in topic quizzes.
  other('Other');

  const QuizTheme(this.label);

  final String label;

  /// Themes covered by the general quiz, one question each.
  static const quizThemes = [
    prize, otp, urgency, parcel, job, bankMessage, shortLink, reporting, //
  ];
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    this.theme = QuizTheme.other,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;

  /// `null` for general questions that apply to every scam type.
  final ScamCategory? category;
  final QuizTheme theme;
  final String question;
  final List<String> options;
  final int correctIndex;

  /// Shown on the result screen after answering.
  final String explanation;

  String get correctOption => options[correctIndex];

  static String letter(int index) => String.fromCharCode(65 + index);
}
