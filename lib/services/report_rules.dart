import '../models/scam_report.dart';
import 'scam_detector.dart';
import 'sender_id.dart';

/// "REPORT VALIDATION", "FALSE REPORT PREVENTION" and "SUGGESTED REPORT
/// REASONS" from the detection pseudocode.
class ReportRules {
  static const warning = 'Only submit a report if there is suspicious '
      'behaviour such as unsafe links, payment requests, OTP requests, '
      'impersonation, or scam like messages.';

  static const confirmation =
      'I confirm that this report is based on suspicious behaviour';

  /// "ValidateReport": the message to show if the report cannot be
  /// submitted.
  static String? validate({
    required String sender,
    required String message,
    required String? category,
    required List<String> reasons,
    required bool confirmed,
  }) {
    if (sender.trim().isEmpty) return 'Please enter sender information';
    if (message.trim().isEmpty) return 'Please enter report details';
    if (category == null || category.isEmpty) {
      return 'Please select scam category';
    }
    if (reasons.isEmpty) return 'Select at least one report reason';
    if (!confirmed) return 'Please confirm your report';
    return null;
  }

  /// "report information is unclear": too short to review, or only "Other"
  /// as the reason.
  static bool isUnclear(String message, List<String> reasons) =>
      message.trim().length < 15 ||
      (reasons.length == 1 && reasons.single == ReportReasons.other);

  /// "CheckReportReliability": reports about verified or pending reference
  /// senders, low-risk messages or unclear reports wait for manual
  /// verification and do not change the sender's report count.
  static ReportStatus statusFor(ScanResult result, {required bool unclear}) =>
      result.referenceVerified ||
              result.senderTrust == SenderTrust.referencePending ||
              result.classification == Classification.lowRisk ||
              unclear
          ? ReportStatus.manualVerification
          : ReportStatus.userReported;

  /// "SuggestReportReasons".
  static List<String> suggestReasons(ScanResult result) {
    final s = result.signals;
    return [
      if (s.contains(ScanSignal.link) || s.contains(ScanSignal.appInstall))
        ReportReasons.suspiciousLink,
      if (s.contains(ScanSignal.personalInfoRequest)) ReportReasons.askedForOtp,
      if (s.contains(ScanSignal.financial)) ReportReasons.requestedPayment,
      if (s.contains(ScanSignal.organisationClaim) &&
          !result.referenceVerified)
        ReportReasons.impersonated,
      if (s.contains(ScanSignal.prize) || s.contains(ScanSignal.job))
        ReportReasons.fakePrizeOrJob,
      if (s.contains(ScanSignal.urgency) || s.contains(ScanSignal.threat))
        ReportReasons.urgentOrThreatening,
    ];
  }
}
