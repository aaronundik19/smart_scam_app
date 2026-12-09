import 'report_database.dart';
import 'scam_detector.dart';
import 'sender_id.dart';

class PhoneCheckResult {
  const PhoneCheckResult({
    required this.normalized,
    required this.label,
    required this.risk,
    required this.trust,
    this.match = const SenderMatch(),
    this.reportCount = 0,
    this.scamType,
    this.blacklistReview = false,
  });

  const PhoneCheckResult.empty()
      : normalized = '',
        label = 'Please enter a phone number',
        risk = Classification.lowRisk,
        trust = SenderTrust.notProvided,
        match = const SenderMatch(),
        reportCount = 0,
        scamType = null,
        blacklistReview = false;

  /// Standard format, e.g. `0123456789`, `66628` or `80000MAXIS`.
  final String normalized;

  /// What the checker shows as the result, e.g. "Official Telco" or
  /// "Reported Number".
  final String label;

  /// "phone_risk".
  final Classification risk;
  final SenderTrust trust;
  final SenderMatch match;

  /// "accepted_report_count".
  final int reportCount;
  final String? scamType;

  /// Enough verified reports to need blacklist review.
  final bool blacklistReview;

  bool get isValid => normalized.isNotEmpty;

  /// "reference_verified".
  bool get referenceVerified => trust.isOfficial;
  bool get isInternational => SenderId.isInternational(normalized);
  String get display => SenderId.format(normalized);
}

/// "PHONE NUMBER CHECKER" from the detection pseudocode.
class PhoneChecker {
  const PhoneChecker({this.database = const ReportDatabase()});

  final ReportDatabase database;

  PhoneCheckResult check(String input) {
    final number = SenderId.normalize(input);
    if (number.length < 3) return const PhoneCheckResult.empty();

    final match = SenderId.lookup(number);
    final trust = match.isEmpty ? SenderTrust.unknown : match.trust;
    if (trust.isOfficial) {
      return PhoneCheckResult(
        normalized: number,
        label: trust.label,
        risk: Classification.lowRisk,
        trust: trust,
        match: match,
      );
    }

    final count = database.acceptedReportCount(number);
    final (label, risk) = count >= ReportDatabase.highRiskThreshold
        ? ('High report-based scam risk', Classification.scamDetected)
        : count >= 1
            ? ('Reported Number', Classification.suspicious)
            : trust == SenderTrust.referencePending
                ? (trust.label, Classification.suspicious)
                : ('Unknown Number', Classification.suspicious);
    return PhoneCheckResult(
      normalized: number,
      label: label,
      risk: risk,
      trust: trust,
      match: match,
      reportCount: count,
      scamType: database.demoRecord(number)?.scamType,
      blacklistReview: database.needsBlacklistReview(number),
    );
  }
}
