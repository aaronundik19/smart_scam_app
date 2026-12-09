import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/scam_report.dart';
import '../../services/phone_checker.dart';
import '../../services/report_database.dart';
import '../../services/scam_detector.dart';
import '../../services/sender_id.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/risk_style.dart';
import '../profile/report_screen.dart';

/// Prototype page 7 ("CheckPhoneNumber").
class PhoneCheckerScreen extends StatefulWidget {
  const PhoneCheckerScreen({super.key});

  @override
  State<PhoneCheckerScreen> createState() => _PhoneCheckerScreenState();
}

class _PhoneCheckerScreenState extends State<PhoneCheckerScreen> {
  final _controller = TextEditingController();
  String _checked = '';
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    FocusScope.of(context).unfocus();
    final app = AppStateScope.read(context);
    final input = _controller.text;
    if (!app.phoneChecker.check(input).isValid) {
      setState(() {
        _error = 'Please enter a phone number';
        _checked = '';
      });
      return;
    }
    setState(() {
      _error = null;
      _checked = input;
    });
    app.recordScan();
  }

  @override
  Widget build(BuildContext context) {
    // Re-checked on every build so new reports show up straight away.
    final result = _checked.isEmpty
        ? null
        : AppStateScope.of(context).phoneChecker.check(_checked);
    return AppPage(
      title: 'Phone Number Checker',
      children: [
        const FieldLabel('Phone Number or Sender ID'),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: '+60 12 345 6789',
            errorText: _error,
          ),
          onSubmitted: (_) => _check(),
        ),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _check, child: const Text('Check Number')),
        if (result != null) ...[
          const SizedBox(height: 24),
          _PhoneResultCard(result: result),
        ],
        const SizedBox(height: 16),
        const Text(
          'Results based on demo database and reports on this device.',
          textAlign: TextAlign.center,
          style: noteStyle,
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => openExternal(context, AppInfo.semakMuleUrl),
          child: const Text('Check on Semak Mule (PDRM)'),
        ),
        if (result != null) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ReportScreen(
                    initialSender: _checked,
                    initialCategory: 'Phone Call Scam',
                    extraSuggestions: const [ReportReasons.suspiciousCall],
                    manualReview: result.referenceVerified,
                  ),
                ),
              ),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: Text(result.referenceVerified
                  ? 'Request Manual Review'
                  : 'Report This Number'),
            ),
          ),
        ],
      ],
    );
  }
}

class _PhoneResultCard extends StatelessWidget {
  const _PhoneResultCard({required this.result});

  final PhoneCheckResult result;

  @override
  Widget build(BuildContext context) {
    final risk = 'Risk: ${result.risk.label}';
    final organisations = result.match.organisationLabel;
    final times = result.reportCount == 1 ? 'time' : 'times';

    if (result.referenceVerified) {
      return AlertCard(
        kind: AlertKind.safe,
        title: '✅ ${result.label}',
        message: '${result.display} matches the verified sender reference for '
            '$organisations.\n$risk\n\nCaller ID and SMS sender names can be '
            'faked. If anyone asks for your OTP, PIN or money, hang up and '
            'contact the organisation yourself.',
      );
    }

    final lines = <String>[
      result.display,
      risk,
      if (result.reportCount > 0) 'Reported ${result.reportCount} $times.',
      if (result.scamType != null) 'Type: ${result.scamType}',
      if (result.risk == Classification.scamDetected)
        'This is based on user reports. It is not official confirmation that '
            'the number belongs to a scammer.',
      if (result.blacklistReview)
        'Flagged for blacklist review (${ReportDatabase.blacklistThreshold}+ '
            'verified reports).',
      if (result.reportCount == 0 && result.trust == SenderTrust.referencePending)
        result.match.isReportingContact
            ? '$organisations is a reporting hotline that you call. It is not '
                'an authenticated SMS sender.'
            : result.match.isAmbiguous
                ? 'Shared or ambiguous sender identifier: listed for '
                    '$organisations.'
                : 'Listed for $organisations, but the listing has not been '
                    'verified from an official source yet.',
      if (result.reportCount == 0 && result.trust == SenderTrust.unknown)
        'Not in the sender reference database and no reports yet. Be careful '
            'with unexpected calls or messages and verify through official '
            'channels.',
      if (result.isInternational)
        'This is an international number. Be extra careful with unexpected '
            'overseas calls.',
    ];
    return AlertCard(
      kind: result.risk.alertKind,
      title: switch (result.risk) {
        Classification.scamDetected => '🔴 ${result.label}',
        _ when result.reportCount > 0 => '🟠 ${result.label}',
        _ => result.label,
      },
      message: lines.join('\n'),
    );
  }
}
