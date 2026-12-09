import 'package:flutter/material.dart';

import '../../data/learning_content.dart';
import '../../models/scam_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../quiz/quiz_intro_screen.dart';
import 'safety_tips_screen.dart';

/// Prototype page 9, for every scam type: explanation, a real-life example
/// and warning signs.
class CategoryDetailScreen extends StatefulWidget {
  const CategoryDetailScreen({super.key, required this.category});

  final ScamCategory category;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppStateScope.read(context).recordLessonViewed(widget.category);
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final lesson = lessons[category]!;
    const body = TextStyle(fontSize: 15, height: 1.5);
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: category.title,
      children: [
        Center(child: Text(category.emoji, style: const TextStyle(fontSize: 64))),
        const SizedBox(height: 24),
        Text(lesson.summary, style: body),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(children: [
            const TextSpan(
              text: 'Remember: ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: lesson.remember),
          ]),
          style: body,
        ),
        const SizedBox(height: 24),
        const SectionHeading('Real-life example'),
        AppCard(
          accentBar: AppColors.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '"${lesson.example}"',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (lesson.exampleTranslation != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Translation: ${lesson.exampleTranslation}',
                  style: noteStyle,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading('Warning signs'),
        BulletList(lesson.warningSigns),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => open(SafetyTipsScreen(category: category)),
          child: const Text('View More Tips'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => open(QuizIntroScreen(category: category)),
          child: const Text('Take a Quiz on This Topic'),
        ),
      ],
    );
  }
}
