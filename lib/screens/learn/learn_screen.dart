import 'package:flutter/material.dart';

import '../../models/scam_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../quiz/quiz_intro_screen.dart';
import 'category_detail_screen.dart';
import 'safety_tips_screen.dart';

/// Prototype page 8.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewed = AppStateScope.of(context).progress.lessonsViewed;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: 'Learn About Common Scams',
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.15,
          children: [
            for (final category in ScamCategory.values)
              _CategoryTile(
                category: category,
                viewed: viewed.contains(category.name),
                onTap: () => open(CategoryDetailScreen(category: category)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        MenuCard(
          emoji: '✅',
          title: 'Safety Tips',
          subtitle: "Simple do's and don'ts to stay safe.",
          onTap: () => open(const SafetyTipsScreen()),
        ),
        MenuCard(
          emoji: '🎯',
          title: 'Quiz Time',
          subtitle: 'Test your scam awareness and earn points.',
          onTap: () => open(const QuizIntroScreen()),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.viewed,
    required this.onTap,
  });

  final ScamCategory category;
  final bool viewed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(category.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 10),
                Text(
                  category.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (viewed)
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: AppColors.accent,
                semanticLabel: 'Viewed',
              ),
            ),
        ],
      ),
    );
  }
}
