import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/scam_report.dart';
import '../../services/report_database.dart';
import '../../services/report_rules.dart';
import '../../services/scam_detector.dart';
import '../../services/sender_id.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/risk_style.dart';
import 'report_history_screen.dart';

/// Feedback and Reporting Module: the NSRC hotline and the report form
/// ("OpenReportForm", "ValidateReport", "SubmitReport").
class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    this.initialSender,
    this.initialMessage,
    this.scan,
    this.initialCategory,
    this.extraSuggestions = const [],
    this.manualReview = false,
  });

  final String? initialSender;
  final String? initialMessage;

  /// The scan this report comes from, shown at the top and used to pre-fill
  /// the scam category.
  final ScanResult? scan;
  final String? initialCategory;

  /// Reasons to suggest in addition to those found in the message.
  final List<String> extraSuggestions;

  /// The sender matches a verified reference, so this is a manual review
  /// request rather than a scam report.
  final bool manualReview;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late final _sender = TextEditingController(text: widget.initialSender);
  late final _message = TextEditingController(text: widget.initialMessage);
  late String? _category = widget.initialCategory ??
      (widget.scan == null
          ? null
          : ScamCategories.forDetectedType(widget.scan!.detectedType));
  final _selected = <String>{};
  bool _confirmed = false;
  String? _error;
  ReportSubmission? _submission;

  /// Rebuilds the category selector after the form is cleared.
  int _formVersion = 0;

  /// The error, duplicate notice or confirmation under the Submit button.
  final _feedbackKey = GlobalKey();

  bool get _manualReview =>
      widget.manualReview || (widget.scan?.referenceVerified ?? false);

  MessageChannel get _channel => widget.scan?.channel ?? MessageChannel.sms;

  @override
  void dispose() {
    _sender.dispose();
    _message.dispose();
    super.dispose();
  }

  /// Scrolls the feedback under the Submit button into view.
  void _showFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _feedbackKey.currentContext;
      if (context == null || !context.mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  Future<void> _submit() async {
    final reasons = [
      for (final r in ReportReasons.all)
        if (_selected.contains(r)) r,
    ];
    final error = ReportRules.validate(
      sender: _sender.text,
      message: _message.text,
      category: _category,
      reasons: reasons,
      confirmed: _confirmed,
    );
    if (error != null) {
      setState(() {
        _error = error;
        _submission = null;
      });
      _showFeedback();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final submission = await AppStateScope.read(context).submitReport(
      sender: _sender.text,
      message: _message.text,
      category: _category!,
      reasons: reasons,
      channel: _channel,
    );
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(submission.duplicate
          ? 'You have already reported this sender'
          : 'Report Submitted Successfully'),
    ));
    setState(() {
      _submission = submission;
      _error = null;
      if (!submission.duplicate) {
        _selected.clear();
        _confirmed = false;
        _category = null;
        _formVersion++;
        _sender.clear();
        _message.clear();
      }
    });
    _showFeedback();
  }

  void _openHistory() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ReportHistoryScreen()),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final scan = widget.scan;
    final hasInput =
        _sender.text.trim().isNotEmpty || _message.text.trim().isNotEmpty;
    final suggested = {
      ...widget.extraSuggestions,
      if (hasInput)
        ...ReportRules.suggestReasons(app.detector.analyse(
          _message.text,
          sender: _sender.text,
          channel: _channel,
        )),
    };
    final submission = _submission;
    final candidates = app.reportDatabase.candidatePhrases;
    final historyCount = app.reports.length;

    return AppPage(
      title: _manualReview ? 'Request Manual Review' : 'Report a Scam',
      children: [
        _ChannelCard(
          emoji: '📞',
          title: 'Lost money? Call NSRC ${AppInfo.scamHotline} now',
          body: 'The National Scam Response Centre can act fast to freeze the '
              'money. Call immediately, then make a police report.',
          action: 'Call ${AppInfo.scamHotline}',
          onAction: () => openExternal(context, 'tel:${AppInfo.scamHotline}'),
        ),
        const SizedBox(height: 8),
        SectionHeading(
            _manualReview ? 'Ask for a manual review' : 'Report Scam Message'),
        if (scan != null) ...[
          AppCard(
            accentBar: scan.classification.color,
            padding: const EdgeInsets.all(14),
            child: Text(
              [
                'From your scan',
                '${scan.classification.label} · ${scan.totalRisk} points',
                if (scan.displayType != null) scan.displayType!,
                'Sender: ${describeSender(scan)}',
              ].join('\n'),
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
          ),
          const SizedBox(height: 12),
        ],
        const AlertCard(
          kind: AlertKind.warning,
          title: '⚠️ Before you report',
          message: ReportRules.warning,
        ),
        const SizedBox(height: 16),
        const FieldLabel('Sender / Phone Number'),
        TextField(
          controller: _sender,
          autocorrect: false,
          decoration:
              const InputDecoration(hintText: 'e.g. 012-345 6789 or 66628'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Message or what happened'),
        TextField(
          controller: _message,
          minLines: 3,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste the message, or describe the call',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Scam category'),
        DropdownButtonFormField<String>(
          key: ValueKey(_formVersion),
          initialValue: _category,
          isExpanded: true,
          dropdownColor: AppColors.card,
          decoration: const InputDecoration(hintText: 'Select scam category'),
          items: [
            for (final category in ScamCategories.all)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Reasons for reporting'),
        if (suggested.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('✨ marks reasons suggested from the message',
                style: noteStyle),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final reason in ReportReasons.all)
              FilterChip(
                label: Text(
                  suggested.contains(reason) ? '✨ $reason' : reason,
                ),
                selected: _selected.contains(reason),
                onSelected: (selected) => setState(() {
                  selected ? _selected.add(reason) : _selected.remove(reason);
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _confirmed,
          onChanged: (value) => setState(() => _confirmed = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text(ReportRules.confirmation,
              style: TextStyle(fontSize: 14)),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _submit,
          child: Text(_manualReview ? 'Request Manual Review' : 'Submit Report'),
        ),
        if (_error != null)
          Padding(
            key: _feedbackKey,
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        if (submission != null)
          Padding(
            key: _feedbackKey,
            padding: const EdgeInsets.only(top: 16),
            child: _SubmissionCard(
              submission: submission,
              reportCount:
                  app.reportDatabase.acceptedReportCount(submission.report.sender),
              onViewHistory: _openHistory,
            ),
          ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: _openHistory,
            child: Text('View Report History ($historyCount)'),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeading('Other official channels'),
        _ChannelCard(
          emoji: '🔍',
          title: 'PDRM Semak Mule',
          body: 'Check whether a phone number or bank account has been linked '
              'to scams in police reports.',
          action: 'Open Semak Mule',
          onAction: () => openExternal(context, AppInfo.semakMuleUrl),
        ),
        const _ChannelCard(
          emoji: '👮',
          title: 'Make a police report',
          body: 'If you have lost money or personal data, lodge a report at '
              'the nearest police station.',
        ),
        const SizedBox(height: 16),
        const SectionHeading('Candidate scam phrases'),
        Text(
          'Phrases found in ${ReportDatabase.patternThreshold} or more reports. '
          'They are awaiting review and are not used in detection until '
          'approved.',
          style: noteStyle,
        ),
        const SizedBox(height: 8),
        if (candidates.isEmpty)
          const Text('None yet.', style: TextStyle(fontSize: 14))
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in candidates)
                Pill('"${c.phrase}" · ${c.reportCount} reports'),
            ],
          ),
      ],
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({
    required this.submission,
    required this.reportCount,
    required this.onViewHistory,
  });

  final ReportSubmission submission;
  final int reportCount;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final report = submission.report;
    final date = report.createdAt;
    if (submission.duplicate) {
      return AlertCard(
        kind: AlertKind.warning,
        title: 'You have already reported this sender',
        message: 'Existing report: ${report.status.label}, submitted on '
            '${date.day}/${date.month}/${date.year}. The report count for '
            'this sender stays the same.',
      );
    }
    final status = switch (report.status) {
      ReportStatus.userReported =>
        'The sender now has $reportCount accepted '
            '${reportCount == 1 ? 'report' : 'reports'}.',
      _ => 'Reports about listed senders, low-risk messages or unclear '
          'reports are checked manually, so they do not change the sender\'s '
          'risk straight away.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlertCard(
          kind: AlertKind.info,
          title: '✅ Report Submitted Successfully',
          message: [
            'Sender: ${SenderId.format(report.sender)}',
            'Category: ${report.scamCategory}',
            'Reasons: ${report.reasons.join(', ')}',
            'Status: ${report.status.label}',
            '',
            status,
          ].join('\n'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onViewHistory,
          child: const Text('View Report History'),
        ),
      ],
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.emoji,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final String emoji;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$emoji  $title',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(fontSize: 14, height: 1.4)),
            if (action != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: onAction, child: Text(action!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
