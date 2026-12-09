import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scam_app/data/learning_content.dart';
import 'package:smart_scam_app/models/scam_category.dart';
import 'package:smart_scam_app/models/scam_report.dart';
import 'package:smart_scam_app/services/report_database.dart';
import 'package:smart_scam_app/services/scam_detector.dart';
import 'package:smart_scam_app/services/sender_id.dart';

ScamReport _report(
  String sender,
  String message, {
  String reporter = 'guest',
  ReportStatus status = ReportStatus.userReported,
}) =>
    ScamReport(
      id: '$reporter$sender$message',
      reporterId: reporter,
      sender: sender,
      message: message,
      scamCategory: 'Job Offer Scam',
      reasons: const [ReportReasons.other],
      classification: 'Suspicious',
      totalRisk: 6,
      senderTrust: 'Unknown',
      status: status,
      createdAt: DateTime(2026),
    );

void main() {
  const detector = ScamDetector();

  group('content analysis and thresholds (no sender)', () {
    test('prototype quiz message is Suspicious', () {
      final r = detector.analyse(
          'You won RM 5,000 and must pay RM 50 to claim your prize.');
      expect(r.classification, Classification.suspicious);
      expect(r.senderTrust, SenderTrust.notProvided);
      expect(r.scores[ScoreComponent.baseline], 1);
      expect(r.detectedType, 'Prize or Reward Scam');
      expect(r.category, ScamCategory.lottery);
    });

    test('investment scam reaches Scam Detected', () {
      final r = detector.analyse(
          'Join our VIP investment group! Guaranteed 30% profit every week '
          'with crypto. Limited slots, invest RM500 today.');
      expect(r.classification, Classification.scamDetected);
      expect(r.totalRisk, greaterThanOrEqualTo(ScamDetector.scamThreshold));
      expect(r.detectedType, 'Investment Scam');
    });

    test('parcel scam with a link', () {
      final r = detector.analyse(
          'Your parcel is held at customs. Pay RM2.50 to redeliver at '
          'www.pos-redeliver.top');
      expect(r.classification, Classification.scamDetected);
      expect(r.detectedType, 'Parcel Delivery Scam');
      expect(r.category, ScamCategory.authority);
    });

    test('web addresses without http or www count as links', () {
      final r = detector.analyse('Login at secure-bank-login.com today');
      expect(r.signals, contains(ScanSignal.link));
      expect(detector.analyse('Email support@smartscam.my for help').signals,
          isNot(contains(ScanSignal.link)));
    });

    test('ordinary message is Low Risk with no scam type', () {
      final r = detector.analyse(
          'Hi, the FYP meeting has moved to 3pm tomorrow at Block B.');
      expect(r.classification, Classification.lowRisk);
      expect(r.totalRisk, 1);
      expect(r.displayType, isNull);
    });

    test('every lesson example is flagged', () {
      for (final entry in lessons.entries) {
        expect(detector.analyse(entry.value.example).isSuspicious, isTrue,
            reason: entry.key.name);
      }
    });

    test('keywords must stand alone but may touch numbers', () {
      expect(findKeywords('nak pinjam duit', ['pin']), isEmpty);
      expect(findKeywords('please confirm', ['rm']), isEmpty);
      expect(findKeywords('pay rm50 now', ['rm']), ['rm']);
      expect(findKeywords('press 10 now', ['press 1']), isEmpty);
      expect(findKeywords('press 1 now', ['press 1']), ['press 1']);
    });
  });

  group('sender verification', () {
    test('verified Maxis sender gets protection and stays Low Risk', () {
      final r = detector.analyse(
        'Your bill of RM88.00 is due on 25/10. Pay via the Maxis app to avoid '
        'barring.',
        sender: '80000 MAXIS',
      );
      expect(r.senderTrust, SenderTrust.officialTelco);
      expect(r.referenceVerified, isTrue);
      expect(r.classification, Classification.lowRisk);
      expect(r.totalRisk, ScamDetector.verifiedSenderCap);
      expect(r.scores[ScoreComponent.officialLimit], lessThan(0));
      expect(r.detectedType, 'Official Telco Notice');
    });

    test('verified sender with a link needs verification', () {
      final r = detector.analyse(
        'Your line is barred. Pay at http://maxis-pay.click now.',
        sender: '80123 MAXIS',
      );
      expect(r.classification, isNot(Classification.lowRisk));
      expect(r.detectedType, 'Official Sender Requires Verification');
      expect(r.scores[ScoreComponent.officialLimit], 0);
    });

    test('verified sender with a callback number breaks the SMS rule', () {
      final r = detector.analyse(
        'Your line will be barred. Call 03-1234 5678 to avoid barring.',
        sender: '80000 MAXIS',
      );
      expect(r.signals, contains(ScanSignal.smsPolicy));
      expect(r.classification, isNot(Classification.lowRisk));
      expect(r.detectedType, 'Official Sender Requires Verification');
    });

    test('bank short code is a reference pending verification', () {
      final r = detector.analyse(
        'BANK: RM250.00 was debited from your account ending 1234.',
        sender: '66628',
      );
      expect(r.senderTrust, SenderTrust.referencePending);
      expect(r.referenceVerified, isFalse);
      expect(r.scores[ScoreComponent.baseline], 0);
      expect(r.senderMatch.organisations, {'Maybank'});
      expect(r.classification, Classification.lowRisk);
      expect(r.reasons.map((x) => x.title),
          contains('Sender matches a reference pending verification'));
    });

    test('shared short codes are ambiguous', () {
      final shared = detector.analyse('Hello', sender: '66300');
      expect(shared.senderMatch.isAmbiguous, isTrue);
      expect(shared.senderTrust, SenderTrust.referencePending);
      expect(shared.reasons.map((x) => x.title),
          contains('Shared or ambiguous sender identifier'));
      expect(SenderId.lookup('28882').isAmbiguous, isTrue);
    });

    test('997 is a reporting hotline, not an SMS sender', () {
      final r = detector.analyse('Your account is safe', sender: '997');
      expect(r.senderTrust, SenderTrust.referencePending);
      expect(r.senderMatch.isReportingContact, isTrue);
    });

    test('plain "MAXIS" does not match the verified 80XXX format', () {
      final r = detector.analyse('Hello', sender: 'MAXIS');
      expect(r.senderTrust, SenderTrust.unknown);
    });

    test('bank message from a mobile number', () {
      final r = detector.analyse(
        'MAYBANK: Your account has been suspended. Verify within 24 hours at '
        'http://secure-bank-login.com and enter your TAC.',
        sender: '+60 11-2345 6789',
      );
      expect(r.senderTrust, SenderTrust.untrusted);
      expect(r.classification, Classification.scamDetected);
      expect(r.signals, contains(ScanSignal.impersonation));
      expect(r.reasons.map((x) => x.title),
          contains('Bank claim from an unverified mobile sender'));
    });

    test('police message from a mobile number is at least Suspicious', () {
      final r = detector.analyse(
        'This is PDRM. Your case has been referred to the court.',
        sender: '0176655443',
      );
      expect(r.senderTrust, SenderTrust.untrusted);
      expect(r.classification, isNot(Classification.lowRisk));
    });

    test('a friend mentioning the bank is not impersonation', () {
      final r = detector.analyse(
        "I'm at the bank now. Will call you after this.",
        sender: '0139876543',
      );
      expect(r.senderTrust, SenderTrust.unknown);
      expect(r.classification, Classification.lowRisk);
    });

    test('reported demo number adds number reputation', () {
      final r = detector.analyse('Hi, call me back.', sender: '012-345 6789');
      expect(r.reportCount, 14);
      expect(r.scores[ScoreComponent.number], 28);
      expect(r.blacklistReview, isTrue);
      expect(r.classification, Classification.scamDetected);
    });
  });

  group('Malaysian SMS safety rules', () {
    test('only apply to SMS', () {
      const message = 'Check this: http://bit.ly/abc';
      expect(detector.analyse(message).signals, contains(ScanSignal.smsPolicy));
      expect(
        detector
            .analyse(message, channel: MessageChannel.whatsapp)
            .signals,
        isNot(contains(ScanSignal.smsPolicy)),
      );
    });

    test('a number is only a callback request with a contact word', () {
      expect(
        detector.analyse('Ref 0312345678 amount RM50').signals,
        isNot(contains(ScanSignal.callbackRequest)),
      );
      expect(
        detector.analyse('Please call 03-1234 5678').signals,
        contains(ScanSignal.callbackRequest),
      );
    });

    test('a genuine OTP message mentions but does not request the OTP', () {
      final r = detector.analyse(
        'Your OTP for online banking is 739201. Do not share this code.',
        sender: '66628',
      );
      expect(r.signals, isNot(contains(ScanSignal.personalInfoRequest)));
      expect(r.classification, Classification.lowRisk);
    });
  });

  group('rules kept from version 2', () {
    test('no sender: a request for card details is Scam Detected', () {
      final r = detector.analyse(
          'Dear customer, your credit card ending 4521 has been locked. Reply '
          'with your card number and CVV to unlock.');
      expect(r.classification, Classification.scamDetected);
      expect(r.reasons.map((x) => x.title),
          contains('Unverified sender requested sensitive information'));
    });

    test('Malay police threat', () {
      final r = detector.analyse(
          'Ini adalah pihak polis. Kes anda telah dirujuk ke mahkamah. Tekan 1 '
          'untuk bercakap dengan pegawai.');
      expect(r.classification, isNot(Classification.lowRisk));
      expect(r.signals, contains(ScanSignal.threat));
      expect(r.detectedType, 'Impersonation Scam');
    });

    test('"Hi Mum, new number" is a Family Impersonation Scam', () {
      final r = detector.analyse(
          'Hi Mum, this is my new number. My phone broke. Can you help me with '
          'something urgent?');
      expect(r.classification, Classification.suspicious);
      expect(r.detectedType, 'Family Impersonation Scam');
    });

    test('APK install request is a Malicious App Scam', () {
      final r = detector.analyse(
          'Please install this app to update your bank security: '
          'download bank-update.apk');
      expect(r.isSuspicious, isTrue);
      expect(r.detectedType, 'Malicious App Scam');
      expect(r.category, ScamCategory.banking);
    });

    test('asking you to call a reported number', () {
      final r = detector.analyse(
        'Please call 012-345 6789 about your account.',
        sender: '0187776655',
      );
      expect(r.signals, contains(ScanSignal.reportedCallback));
      expect(r.isSuspicious, isTrue);
    });

    test('ordinary requests for help stay Low Risk', () {
      for (final message in [
        'Can you help me carry the boxes tomorrow?',
        'Boleh tolong ambil saya di stesen bas?',
        'Mak dah transfer duit belanja minggu ni.',
      ]) {
        expect(detector.analyse(message).classification,
            Classification.lowRisk, reason: message);
      }
    });
  });

  group('reports', () {
    ScanResult scanWith(List<ScamReport> reports) => ScamDetector(
          database: ReportDatabase(reports: reports, demoNumbers: const []),
        ).analyse('Hello', sender: '012-999 8888');

    test('each reporter counts once', () {
      expect(
        scanWith([
          _report('0129998888', 'Pay now'),
          _report('0129998888', 'Pay again'),
        ]).reportCount,
        1,
      );
      final two = scanWith([
        _report('0129998888', 'Pay now', reporter: 'user:a@x.com'),
        _report('0129998888', 'Pay now', reporter: 'user:b@x.com'),
      ]);
      expect(two.reportCount, 2);
      expect(two.scores[ScoreComponent.number], 4);
    });

    test('manual verification and rejected reports are not counted', () {
      final r = scanWith([
        _report('0129998888', 'a', status: ReportStatus.manualVerification),
        _report('0129998888', 'b',
            reporter: 'user:b@x.com', status: ReportStatus.rejected),
      ]);
      expect(r.reportCount, 0);
    });

    test('candidate phrases are listed but not used in scoring', () {
      final database = ReportDatabase(
        reports: [
          _report('0111111111', 'Sertai kumpulan kerja online mudah sekarang'),
          _report('0122222222', 'Mahu kerja online mudah? Klik sini'),
          _report('0133333333', 'Kerja online mudah, gaji tinggi'),
        ],
        demoNumbers: const [],
      );
      expect(database.candidatePhrases.map((p) => p.phrase),
          contains('kerja online mudah'));
      const message = 'Jom kerja online mudah dengan kami';
      expect(
        ScamDetector(database: database).analyse(message).totalRisk,
        detector.analyse(message).totalRisk,
      );
    });
  });
}
