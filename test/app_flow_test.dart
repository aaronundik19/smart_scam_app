import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_scam_app/main.dart';
import 'package:smart_scam_app/models/scam_report.dart';
import 'package:smart_scam_app/services/share_receiver.dart';
import 'package:smart_scam_app/state/app_state.dart';

Future<AppState> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final appState = await AppState.load();
  await tester.pumpWidget(SmartScamApp(appState: appState));
  return appState;
}

/// Scrolls the current screen until [finder] is built, as a user would.
Future<Finder> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find
        .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
        .first;
    // Back to the top, then down until the widget is built.
    await tester.drag(scrollable, const Offset(0, 5000));
    await tester.pumpAndSettle();
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  return finder;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, Finder field, String text) async {
  await _scrollTo(tester, field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _enterAsGuest(WidgetTester tester) async {
  await _tap(tester, find.text('Continue'));
  await _tap(tester, find.text('Continue as Guest'));
}

Future<void> _openMessageDetector(WidgetTester tester) async {
  await _tap(tester, find.text('Scan'));
  await _tap(tester, find.text('Scan a Message'));
}

Finder _field(String hint) => find.widgetWithText(TextField, hint);

void main() {
  testWidgets('guest scans a scam message and sees why it is risky',
      (tester) async {
    final appState = await _pumpApp(tester);
    expect(find.text('Stay Smart, Stay Safe Online'), findsOneWidget);

    await _enterAsGuest(tester);
    expect(find.text('Hello, Guest!'), findsOneWidget);

    await _tap(tester, find.text('🔍  Scan Message / Check Number'));
    expect(find.text('Select Detection Mode'), findsOneWidget);
    await _tap(tester, find.text('Scan a Message'));

    await _enter(
      tester,
      _field('Paste your message here...'),
      'Your bank account is locked. Send your OTP now to claim your reward.',
    );
    await _tap(tester, find.text('Scan Now'));
    expect(await _scrollTo(tester, find.text('⚠️ Scam Detected!')),
        findsOneWidget);
    expect(appState.progress.scans, 1);

    await _tap(tester, find.text('Learn Why'));
    expect(find.text('Why This Looks Risky'), findsOneWidget);
    expect(await _scrollTo(tester, find.text('Score breakdown')), findsOneWidget);
    expect(
      await _scrollTo(
          tester, find.text('Sensitive information request detected')),
      findsOneWidget,
    );

    await _tap(tester, find.text('Learn About Banking & OTP Scams'));
    expect(await _scrollTo(tester, find.text('View More Tips')), findsOneWidget);
    expect(appState.progress.lessonsViewed, contains('banking'));
  });

  testWidgets('verified Maxis sender is Low Risk', (tester) async {
    await _pumpApp(tester);
    await _enterAsGuest(tester);
    await _openMessageDetector(tester);
    await _enter(tester, _field('e.g. 66628, 80000 MAXIS or 012-345 6789'),
        '80000 MAXIS');
    await _enter(
      tester,
      _field('Paste your message here...'),
      'Your bill of RM88.00 is due on 25/10. Pay via the Maxis app.',
    );
    await _tap(tester, find.text('Scan Now'));
    expect(await _scrollTo(tester, find.text('✅ Low Risk')), findsOneWidget);
    expect(find.textContaining('Official Telco ✓'), findsOneWidget);
    expect(await _scrollTo(tester, find.text('Request Manual Review')),
        findsOneWidget);
  });

  testWidgets('report flow: validation, submission and history',
      (tester) async {
    final appState = await _pumpApp(tester);
    await _enterAsGuest(tester);
    await _openMessageDetector(tester);
    await _enter(
      tester,
      _field('Paste your message here...'),
      'Your account is locked. Reply with your OTP at http://bit.ly/x now.',
    );
    await _tap(tester, find.text('Scan Now'));
    await _tap(tester, find.text('Report This Scam'));
    expect(find.text('Report a Scam'), findsOneWidget);
    expect(find.textContaining('From your scan'), findsOneWidget);

    await _tap(tester, find.text('Submit Report'));
    expect(await _scrollTo(tester, find.text('Please enter sender information')),
        findsOneWidget);

    await _enter(
        tester, _field('e.g. 012-345 6789 or 66628'), '012-999 8888');
    await _tap(tester, find.text('Submit Report'));
    expect(
        await _scrollTo(tester, find.text('Select at least one report reason')),
        findsOneWidget);

    await _tap(tester, find.text('✨ ${ReportReasons.suspiciousLink}'));
    await _tap(tester, find.text('Submit Report'));
    expect(await _scrollTo(tester, find.text('Please confirm your report')),
        findsOneWidget);

    await _tap(tester, find.byType(Checkbox));
    await _tap(tester, find.text('Submit Report'));
    expect(
        await _scrollTo(tester, find.text('✅ Report Submitted Successfully')),
        findsOneWidget);
    final report = appState.reports.single;
    expect(report.status, ReportStatus.userReported);
    expect(report.sender, '0129998888');
    expect(report.scamCategory, 'OTP Scam');

    await _tap(tester, find.text('View Report History'));
    expect(find.text('Total reports: 1'), findsOneWidget);
    await _tap(tester, find.text('Manual Verification'));
    expect(find.text('No reports found'), findsOneWidget);
    await _tap(tester, find.text('All'));
    expect(find.text('User Reported'), findsOneWidget);
  });

  testWidgets('report form requires a scam category', (tester) async {
    await _pumpApp(tester);
    await _enterAsGuest(tester);
    await _tap(tester, find.text('Profile'));
    await _tap(tester, find.text('🚨  Report a Scam'));
    await _enter(
        tester, _field('e.g. 012-345 6789 or 66628'), '012-999 8888');
    await _enter(tester, _field('Paste the message, or describe the call'),
        'Caller said my parcel had drugs and asked for money');
    await _tap(tester, find.text('Submit Report'));
    expect(await _scrollTo(tester, find.text('Please select scam category')),
        findsOneWidget);
  });

  testWidgets('phone checker results', (tester) async {
    await _pumpApp(tester);
    await _enterAsGuest(tester);
    await _tap(tester, find.text('Scan'));
    await _tap(tester, find.text('Check a Phone Number'));

    Future<void> check(String number) async {
      await tester.enterText(find.byType(TextField), number);
      await _tap(tester, find.text('Check Number'));
    }

    await check('+60 12 345 6789');
    expect(find.text('🔴 High report-based scam risk'), findsOneWidget);

    await check('80000 MAXIS');
    expect(find.text('✅ Official Telco'), findsOneWidget);
    expect(await _scrollTo(tester, find.text('Request Manual Review')),
        findsOneWidget);

    await check('66628');
    expect(find.text('Reference Match Pending Verification'), findsOneWidget);

    await check('012-999 8888');
    expect(find.text('Unknown Number'), findsOneWidget);
  });

  testWidgets('8-question quiz ends with a summary and saves progress',
      (tester) async {
    final appState = await _pumpApp(tester);
    await _enterAsGuest(tester);

    await _tap(tester, find.text('Profile'));
    await _tap(tester, find.text('📊  Awareness Progress'));
    expect(find.text('Not Started'), findsOneWidget);
    await _tap(tester, find.text('Take Quiz'));
    await _tap(tester, find.text('Start Quiz'));

    for (var i = 0; i < 8; i++) {
      expect(find.text('Question ${i + 1} of 8'), findsOneWidget);
      await _tap(tester, find.textContaining('A. '));
      expect(
        find.textContaining(RegExp('^(Correct|Incorrect) Answer\$')),
        findsOneWidget,
      );
      await _tap(tester, find.text(i < 7 ? 'Next Question' : 'See Results'));
    }

    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(appState.progress.quizAttempts.length, 1);
    expect(appState.progress.answers.length, 8);
    final level = appState.progress.level.label;
    expect(find.text(level), findsOneWidget);

    await _tap(tester, find.text('View Scores'));
    expect(find.text('Your Awareness Progress'), findsOneWidget);
    expect(find.text(level), findsOneWidget);
  });

  testWidgets('register, log out and log back in', (tester) async {
    final appState = await _pumpApp(tester);
    await _tap(tester, find.text('Continue'));
    await _tap(tester, find.text('Register'));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aaron Undik');
    await tester.enterText(fields.at(1), 'aaron@example.com');
    await tester.enterText(fields.at(2), 'BCS0001');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.enterText(fields.at(4), 'secret123');
    await _tap(tester, find.widgetWithText(ElevatedButton, 'Register'));
    expect(find.text('Hello, Aaron!'), findsOneWidget);

    await _tap(tester, find.text('Profile'));
    await _tap(tester, find.text('Log Out'));
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(appState.hasSession, isFalse);

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'BCS0001');
    await tester.enterText(loginFields.at(1), 'wrong-password');
    await _tap(tester, find.text('Login'));
    expect(find.text('Incorrect email/student ID or password.'), findsOneWidget);

    await tester.enterText(loginFields.at(1), 'secret123');
    await _tap(tester, find.text('Login'));
    expect(find.text('Hello, Aaron!'), findsOneWidget);
  });

  testWidgets('About leads to Privacy, which returns home', (tester) async {
    await _pumpApp(tester);
    await _enterAsGuest(tester);
    await _tap(tester, find.text('Profile'));
    await _tap(tester, find.text('ℹ️  About the App'));
    await _tap(tester, find.text('Next'));
    expect(find.text('Privacy Policy'), findsOneWidget);
    await _tap(tester, find.text('Back to Home'));
    expect(find.text('Hello, Guest!'), findsOneWidget);
  });

  group('Share > SmartScam', () {
    const shared = 'Your account is locked. Reply with your OTP now.';

    testWidgets('text shared while the app is open is scanned', (tester) async {
      await _pumpApp(tester);
      await _enterAsGuest(tester);
      ShareReceiver.instance.debugReceive(shared);
      await tester.pumpAndSettle();
      expect(find.text('Scam Message Detector'), findsOneWidget);
      expect(find.text(shared), findsOneWidget);
      expect(await _scrollTo(tester, find.text('⚠️ Scam Detected!')),
          findsOneWidget);
    });

    testWidgets('text shared before logging in waits for the app',
        (tester) async {
      ShareReceiver.instance.debugReceive(shared);
      await _pumpApp(tester);
      await _enterAsGuest(tester);
      expect(await _scrollTo(tester, find.text('⚠️ Scam Detected!')),
          findsOneWidget);
    });

    testWidgets('signed-in user skips the splash screen', (tester) async {
      ShareReceiver.instance.debugReceive(shared);
      await _pumpApp(tester, prefs: {'session': 'guest'});
      await tester.pumpAndSettle();
      expect(find.text('Scam Message Detector'), findsOneWidget);
      expect(await _scrollTo(tester, find.text('⚠️ Scam Detected!')),
          findsOneWidget);
    });
  });
}
