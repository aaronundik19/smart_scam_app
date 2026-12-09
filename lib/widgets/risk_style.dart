import 'package:flutter/material.dart';

import '../services/scam_detector.dart';
import '../services/sender_id.dart';
import '../theme/app_theme.dart';
import 'common.dart';

extension ClassificationStyle on Classification {
  AlertKind get alertKind => switch (this) {
        Classification.scamDetected => AlertKind.danger,
        Classification.suspicious => AlertKind.warning,
        Classification.lowRisk => AlertKind.safe,
      };

  Color get color => switch (this) {
        Classification.scamDetected => AppColors.danger,
        Classification.suspicious => AppColors.warning,
        Classification.lowRisk => AppColors.safe,
      };

  String get headline => switch (this) {
        Classification.scamDetected => '⚠️ Scam Detected!',
        Classification.suspicious => '⚠️ Suspicious',
        Classification.lowRisk => '✅ Low Risk',
      };
}

/// "0123456789 · Untrusted · reported 3 times", "66628 · Reference Match
/// Pending Verification (Maybank)", or "Not provided".
String describeSender(ScanResult result) {
  if (result.senderTrust == SenderTrust.notProvided) return 'Not provided';
  final organisations = result.senderMatch.organisationLabel;
  final trust = switch (result.senderTrust) {
    final t when t.isOfficial => '${t.label} ✓ ($organisations)',
    SenderTrust.referencePending when organisations.isNotEmpty =>
      '${result.senderTrust.label} ($organisations)',
    final t => t.label,
  };
  return [
    SenderId.format(result.sender),
    trust,
    if (result.reportCount > 0)
      'reported ${result.reportCount} '
          '${result.reportCount == 1 ? 'time' : 'times'}',
    if (result.blacklistReview) 'flagged for blacklist review',
  ].join(' · ');
}

const riskScale = '0–4 Low Risk · 5–8 Suspicious · 9+ Scam Detected';

/// Label for the report button: verified senders get a manual review.
String reportActionLabel(bool referenceVerified) =>
    referenceVerified ? 'Request Manual Review' : 'Report This Scam';
