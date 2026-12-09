import 'package:flutter/material.dart';

import '../../models/awareness_progress.dart';
import '../../models/scam_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/score_ring.dart';
import '../quiz/quiz_intro_screen.dart';
import 'report_screen.dart';

/// Prototype page 14 ("DisplayAwarenessProgress").
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = AppStateScope.of(context).progress;
    final latest = progress.latestAttempt;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: 'Your Awareness Progress',
      children: [
        Center(child: ScoreRing(score: progress.awarenessScore)),
        const SizedBox(height: 16),
        Text(
          progress.level.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: levelColor(progress.level),
          ),
        ),
        const SizedBox(height: 8),
        if (latest == null)
          const Text(
            'Take the awareness quiz to get your score.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          )
        else
          _ChangeMessage(change: progress.changeSinceLastQuiz),
        const SizedBox(height: 24),
        AppCard(
          child: Column(
            children: [
              _StatRow(
                label: 'Quiz attempts',
                value: '${progress.quizAttempts.length}',
              ),
              _StatRow(
                label: 'Latest quiz result',
                value: latest == null
                    ? '-'
                    : '${latest.correct}/${latest.total} (${latest.percentage}%)',
              ),
              _StatRow(
                label: 'Best score',
                value: latest == null ? '-' : '${progress.bestScore}%',
              ),
              _StatRow(
                label: 'Learning topics available',
                value: '${ScamCategory.values.length} '
                    '(${progress.lessonsViewed.length} opened)',
              ),
              _StatRow(
                label: 'Messages and numbers checked',
                value: '${progress.scans}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          accentBar: levelColor(progress.level),
          child: Text(
            progress.level.recommendation,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => open(const QuizIntroScreen()),
          child: Text(latest == null ? 'Take Quiz' : 'Retake Quiz'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => open(const ReportScreen()),
          child: const Text('Report Scam Message'),
        ),
      ],
    );
  }
}

Color levelColor(AwarenessLevel level) => switch (level) {
      AwarenessLevel.high => AppColors.safe,
      AwarenessLevel.moderate => AppColors.warning,
      AwarenessLevel.low => AppColors.danger,
      AwarenessLevel.notStarted => AppColors.textSecondary,
    };

class _ChangeMessage extends StatelessWidget {
  const _ChangeMessage({required this.change});

  final int? change;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 15, height: 1.4);
    const bold = TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent);
    final change = this.change;
    final InlineSpan message;
    if (change == null) {
      message = const TextSpan(text: 'Retake the quiz to see how you improve.');
    } else if (change > 0) {
      message = TextSpan(children: [
        const TextSpan(text: "You've improved "),
        TextSpan(text: '$change%', style: bold),
        const TextSpan(text: ' since last quiz!'),
      ]);
    } else if (change < 0) {
      message = TextSpan(children: [
        const TextSpan(text: 'Your score dropped '),
        TextSpan(text: '${-change}%', style: bold),
        const TextSpan(text: ' since last quiz.'),
      ]);
    } else {
      message = const TextSpan(text: 'Same score as your last quiz.');
    }
    return Text.rich(message, textAlign: TextAlign.center, style: style);
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
