import 'package:flutter/material.dart';

import '../../models/scam_report.dart';
import '../../services/scam_detector.dart';
import '../../services/sender_id.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/risk_style.dart';

enum _Filter {
  all('All'),
  suspicious('Suspicious'),
  scamDetected('Scam Detected'),
  manualVerification('Manual Verification');

  const _Filter(this.label);

  final String label;

  bool matches(ScamReport r) => switch (this) {
        all => true,
        suspicious => r.classification == Classification.suspicious.label,
        scamDetected => r.classification == Classification.scamDetected.label,
        manualVerification => r.status == ReportStatus.manualVerification,
      };
}

/// "ViewReportHistory": the current user's reports, newest first.
class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  _Filter _filter = _Filter.all;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear report history?'),
        content: const Text(
          'This deletes all your reports on this device. Report counts for '
          'those senders will go down.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await AppStateScope.read(context).clearReportHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = AppStateScope.of(context).reports;
    final shown = reports.where(_filter.matches).toList();

    return AppPage(
      title: 'Report History',
      children: [
        Text(
          'Total reports: ${reports.length}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final filter in _Filter.values)
              ChoiceChip(
                label: Text(filter.label),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No reports found',
              textAlign: TextAlign.center,
              style: noteStyle,
            ),
          )
        else
          for (final report in shown) _ReportCard(report: report),
        if (reports.isNotEmpty) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _confirmClear(context),
            child: const Text('Clear History'),
          ),
        ],
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final ScamReport report;

  @override
  Widget build(BuildContext context) {
    final date = report.createdAt;
    final risk = Classification.fromLabel(report.classification);
    final statusColor = switch (report.status) {
      ReportStatus.userReported || ReportStatus.verified => AppColors.danger,
      ReportStatus.manualVerification => AppColors.accent,
      ReportStatus.rejected => AppColors.textSecondary,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        accentBar: risk?.color ?? AppColors.cardBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              SenderId.format(report.sender),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Pill(report.status.label, color: statusColor),
                Pill(report.scamCategory),
                if (risk != null)
                  Pill('${risk.label} · ${report.totalRisk}', color: risk.color),
                Pill('${date.day}/${date.month}/${date.year}'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 6),
            Text(report.reasons.join(' · '), style: noteStyle),
          ],
        ),
      ),
    );
  }
}
