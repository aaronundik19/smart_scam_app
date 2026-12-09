import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scam_app/models/scam_report.dart';
import 'package:smart_scam_app/services/phone_checker.dart';
import 'package:smart_scam_app/services/report_database.dart';
import 'package:smart_scam_app/services/scam_detector.dart';
import 'package:smart_scam_app/services/sender_id.dart';

ScamReport _userReport(String sender, String reporter) => ScamReport(
      id: '$sender$reporter',
      reporterId: reporter,
      sender: sender,
      message: 'Scam call asking for my OTP',
      scamCategory: 'Phone Call Scam',
      reasons: const [ReportReasons.suspiciousCall],
      classification: 'Suspicious',
      totalRisk: 6,
      senderTrust: 'Unknown',
      status: ReportStatus.userReported,
      createdAt: DateTime(2026),
    );

void main() {
  group('SenderId', () {
    test('normalises phone numbers, short codes and sender IDs', () {
      expect(SenderId.normalize('+60 12-345 6789'), '0123456789');
      expect(SenderId.normalize('60123456789'), '0123456789');
      expect(SenderId.normalize('011-1234 5678'), '01112345678');
      expect(SenderId.normalize('66628'), '66628');
      expect(SenderId.normalize('80000 Maxis'), '80000MAXIS');
      expect(SenderId.normalize('29000 MYCD'), '29000MYCD');
      expect(SenderId.normalize('+44 20 7946 0958'), '+442079460958');
      expect(SenderId.normalize('  '), '');
    });

    test('phone number validation and format', () {
      expect(SenderId.normalizePhone('03-8765 4321'), '0387654321');
      expect(SenderId.normalizePhone('1300 88 6688'), '1300886688');
      expect(SenderId.normalizePhone('12345'), isNull);
      expect(SenderId.format('0123456789'), '+60 12-345 6789');
      expect(SenderId.format('66628'), '66628');
      expect(SenderId.isNormalMobile('0387654321'), isFalse);
    });

    test('sender reference lookup', () {
      expect(SenderId.lookup('80123MAXIS').trust, SenderTrust.officialTelco);
      expect(SenderId.lookup('80123HLINK').trust, SenderTrust.officialTelco);
      expect(SenderId.lookup('66628').trust, SenderTrust.referencePending);
      expect(SenderId.lookup('1300886688').organisations, {'Maybank'});
      expect(SenderId.lookup('66300').isAmbiguous, isTrue);
      expect(SenderId.lookup('2691').organisations, {'Digi'});
      expect(SenderId.lookup('0129998888').isEmpty, isTrue);
    });
  });

  group('PhoneChecker (no demo data)', () {
    PhoneCheckResult check(String input, [List<ScamReport> reports = const []]) =>
        PhoneChecker(
          database: ReportDatabase(reports: reports, demoNumbers: const []),
        ).check(input);

    test('verified sender is Low Risk', () {
      final r = check('80000 MAXIS');
      expect(r.label, 'Official Telco');
      expect(r.risk, Classification.lowRisk);
    });

    test('listed bank short code is pending verification', () {
      final r = check('66628');
      expect(r.label, 'Reference Match Pending Verification');
      expect(r.risk, Classification.suspicious);
    });

    test('unknown number is Suspicious', () {
      final r = check('012-999 8888');
      expect(r.label, 'Unknown Number');
      expect(r.risk, Classification.suspicious);
    });

    test('report thresholds use distinct reporters', () {
      expect(check('012-999 8888', [_userReport('0129998888', 'a')]).label,
          'Reported Number');
      final three = [
        for (final reporter in ['a', 'b', 'c'])
          _userReport('0129998888', reporter),
      ];
      final r = check('012-999 8888', three);
      expect(r.label, 'High report-based scam risk');
      expect(r.risk, Classification.scamDetected);
      expect(r.blacklistReview, isFalse);
    });

    test('empty input', () {
      expect(check('').isValid, isFalse);
      expect(check('12').isValid, isFalse);
    });
  });

  test('demo database: prototype example number', () {
    final r = const PhoneChecker().check('+60 12 345 6789');
    expect(r.label, 'High report-based scam risk');
    expect(r.blacklistReview, isTrue);
    expect(r.scamType, isNotNull);
  });
}
