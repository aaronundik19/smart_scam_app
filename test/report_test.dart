import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_scam_app/models/scam_report.dart';
import 'package:smart_scam_app/services/report_rules.dart';
import 'package:smart_scam_app/services/scam_detector.dart';
import 'package:smart_scam_app/state/app_state.dart';

void main() {
  const detector = ScamDetector();

  group('validation', () {
    String? validate({
      String sender = '0123456789',
      String message = 'Asked me to pay a fee',
      String? category = 'Job Offer Scam',
      List<String> reasons = const [ReportReasons.requestedPayment],
      bool confirmed = true,
    }) =>
        ReportRules.validate(
          sender: sender,
          message: message,
          category: category,
          reasons: reasons,
          confirmed: confirmed,
        );

    test('messages in order', () {
      expect(validate(sender: ''), 'Please enter sender information');
      expect(validate(message: ' '), 'Please enter report details');
      expect(validate(category: null), 'Please select scam category');
      expect(validate(reasons: const []), 'Select at least one report reason');
      expect(validate(confirmed: false), 'Please confirm your report');
      expect(validate(), isNull);
    });

    test('unclear reports', () {
      expect(ReportRules.isUnclear('scam', const [ReportReasons.suspiciousLink]),
          isTrue);
      expect(ReportRules.isUnclear('They asked for my OTP by SMS',
          const [ReportReasons.other]), isTrue);
      expect(ReportRules.isUnclear('They asked for my OTP by SMS',
          const [ReportReasons.askedForOtp]), isFalse);
    });
  });

  group('report reliability', () {
    ReportStatus statusOf(String message, String sender,
            {bool unclear = false}) =>
        ReportRules.statusFor(
          detector.analyse(message, sender: sender),
          unclear: unclear,
        );

    const scam = 'Your account is locked. Reply with your OTP at http://bit.ly/x';

    test('suspicious message from an unknown sender is User Reported', () {
      expect(statusOf(scam, '0129998888'), ReportStatus.userReported);
    });

    test('verified and pending references go to Manual Verification', () {
      expect(statusOf(scam, '80000 MAXIS'), ReportStatus.manualVerification);
      expect(statusOf(scam, '66628'), ReportStatus.manualVerification);
    });

    test('low-risk and unclear reports go to Manual Verification', () {
      expect(statusOf('See you at 3pm.', '0129998888'),
          ReportStatus.manualVerification);
      expect(statusOf(scam, '0129998888', unclear: true),
          ReportStatus.manualVerification);
    });
  });

  test('suggested reasons match the message content', () {
    final result = detector.analyse(
      'MAYBANK: Your account is suspended. Pay RM50 within 24 hours at '
      'http://bit.ly/x and reply with your OTP.',
      sender: '0129998888',
    );
    expect(
      ReportRules.suggestReasons(result),
      containsAll([
        ReportReasons.suspiciousLink,
        ReportReasons.askedForOtp,
        ReportReasons.requestedPayment,
        ReportReasons.impersonated,
        ReportReasons.urgentOrThreatening,
      ]),
    );
  });

  test('a second report of the same sender by the same user is a duplicate',
      () async {
    SharedPreferences.setMockInitialValues({'session': 'guest'});
    final app = await AppState.load();
    Future<ReportSubmission> submit() => app.submitReport(
          sender: '012-999 8888',
          message: 'They asked me to pay a deposit for a part-time job',
          category: 'Job Offer Scam',
          reasons: const [ReportReasons.fakePrizeOrJob],
        );

    final first = await submit();
    expect(first.duplicate, isFalse);
    expect(first.report.status, ReportStatus.userReported);

    final second = await submit();
    expect(second.duplicate, isTrue);
    expect(second.report.id, first.report.id);
    expect(app.reports.length, 1);
    expect(app.reportDatabase.acceptedReportCount('0129998888'), 1);

    await app.clearReportHistory();
    expect(app.reports, isEmpty);
  });
}
