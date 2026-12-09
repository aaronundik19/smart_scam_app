import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../services/scam_detector.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/risk_style.dart';
import '../learn/category_detail_screen.dart';
import '../learn/safety_tips_screen.dart';
import '../profile/report_screen.dart';

/// "Learn Why": the classification, how the risk score was calculated, every
/// reason, and links to awareness content for the detected scam type.
class ScanExplanationScreen extends StatelessWidget {
  const ScanExplanationScreen({
    super.key,
    required this.result,
    this.message = '',
    this.senderInput = '',
  });

  final ScanResult result;

  /// The scanned message and sender as typed, used to pre-fill a report.
  final String message;
  final String senderInput;

  static const _nextSteps = [
    "Don't reply, click links or share any codes.",
    'Contact the organisation using its official number or app.',
    "Check the number or bank account on PDRM's Semak Mule.",
    'Already paid or shared details? Call NSRC at 997 and your bank now.',
  ];

  @override
  Widget build(BuildContext context) {
    final category = result.category;
    final color = result.classification.color;
    final type = result.displayType;
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));

    return AppPage(
      title: result.isSuspicious ? 'Why This Looks Risky' : 'Scan Details',
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.classification.label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                  Text(
                    '${result.totalRisk} points',
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (result.totalRisk.clamp(0, 12)) / 12,
                  minHeight: 10,
                  color: color,
                  backgroundColor: AppColors.track,
                ),
              ),
              const SizedBox(height: 8),
              const Text(riskScale, style: noteStyle),
              const SizedBox(height: 14),
              _InfoRow(label: 'Sender', value: describeSender(result)),
              _InfoRow(label: 'Channel', value: result.channel.label),
              if (type != null) _InfoRow(label: 'Type', value: type),
              if (category != null)
                _InfoRow(
                  label: 'Topic',
                  value: '${category.emoji} ${category.title}',
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeading('Score breakdown'),
        AppCard(
          child: Column(
            children: [
              for (final component in ScoreComponent.values)
                if (component != ScoreComponent.check &&
                    (component != ScoreComponent.officialLimit ||
                        result.scores[component] != 0))
                  _ScoreRow(
                    label: component.label,
                    value: result.scores[component] ?? 0,
                  ),
              const Divider(color: AppColors.cardBorder),
              _ScoreRow(label: 'Total risk', value: result.totalRisk, bold: true),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (result.warnings.isNotEmpty) ...[
          SectionHeading(
            result.isSuspicious ? 'Warning signs we found' : 'What we checked',
          ),
          for (final reason in result.warnings) _ReasonCard(reason: reason),
        ],
        if (result.reassurances.isNotEmpty) ...[
          const SizedBox(height: 12),
          const SectionHeading('Signs it may be genuine', color: AppColors.safe),
          for (final reason in result.reassurances) _ReasonCard(reason: reason),
        ],
        const SizedBox(height: 12),
        const SectionHeading('Safety recommendation'),
        AppCard(
          accentBar: color,
          child: Text(
            result.safetyRecommendation,
            style: const TextStyle(fontSize: 15, height: 1.45),
          ),
        ),
        if (result.isSuspicious) ...[
          const SizedBox(height: 24),
          const SectionHeading('What to do now'),
          const BulletList(_nextSteps),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => open(
            category != null
                ? CategoryDetailScreen(category: category)
                : const SafetyTipsScreen(),
          ),
          child: Text(
            category != null ? 'Learn About ${category.title}' : 'View Safety Tips',
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => open(ReportScreen(
            initialSender: senderInput,
            initialMessage: message,
            scan: result,
          )),
          child: Text(reportActionLabel(result.referenceVerified)),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => openExternal(context, AppInfo.semakMuleUrl),
            child: const Text('Check on Semak Mule'),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(label, style: noteStyle),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.value, this.bold = false});

  final String label;
  final int value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            value > 0 && !bold ? '+$value' : '$value',
            style: style.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}

class _ReasonCard extends StatelessWidget {
  const _ReasonCard({required this.reason});

  final DetectionReason reason;

  @override
  Widget build(BuildContext context) {
    final color = reason.isWarning ? AppColors.warning : AppColors.safe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        accentBar: color,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reason.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              reason.explanation,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Pill(
                  reason.component == ScoreComponent.check
                      ? 'Safety check'
                      : '${reason.points > 0 ? '+' : ''}${reason.points} · '
                          '${reason.component.label}',
                  color: color,
                ),
                for (final match in reason.matches)
                  Pill(match, color: AppColors.accent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
