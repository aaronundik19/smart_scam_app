import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scam_app/services/screenshot_parser.dart';

/// Builds lines as they would appear on a 2400px-tall phone screenshot.
List<OcrLine> _screen(List<(double, String)> rows) => [
      for (final (top, text) in rows) OcrLine(text, top: top, bottom: top + 40),
    ];

void main() {
  test('Google Messages screenshot from a bank short code', () {
    final result = ScreenshotParser.parse(
      _screen([
        (20, '10:45'), // status bar
        (22, '5G'),
        (24, '85%'),
        (160, '66628'), // header
        (420, 'Texting with 66628 (SMS/MMS)'),
        (480, 'Today · 10:41 AM'),
        (560, 'RM0.00 MAYBANK: Your account will be suspended.'),
        (610, 'Verify now at http://m2u-secure.com'),
        (660, 'Ref 88812345 on 21/10/2026'),
        (2200, 'RCS chat'),
        (2260, 'Text message'),
      ]),
      imageHeight: 2400,
    );
    expect(result.sender, '66628');
    expect(
      result.message,
      'RM0.00 MAYBANK: Your account will be suspended. '
      'Verify now at http://m2u-secure.com Ref 88812345 on 21/10/2026',
    );
    expect(result.extractedText, contains('Texting with'));
  });

  test('chat screenshot from a mobile number', () {
    final result = ScreenshotParser.parse(
      _screen([
        (30, '9:02 PM'),
        (170, '<'),
        (175, '+60 11-2345 6789'),
        (600, 'Tahniah! Anda menang RM5,000.'),
        (650, 'Bayar yuran RM50 sekarang.'),
        (700, '9:01 PM'),
        (2250, 'Type a message'),
      ]),
      imageHeight: 2400,
    );
    expect(result.sender, '+60 11-2345 6789');
    expect(result.message, 'Tahniah! Anda menang RM5,000. Bayar yuran RM50 sekarang.');
  });

  test('sender ID such as MAXIS is preferred over other header text', () {
    final result = ScreenshotParser.parse(
      _screen([
        (150, 'Messages'),
        (200, 'MAXIS'),
        (600, 'Your bill of RM88.00 is due on 25 Oct.'),
        (650, 'Learn more'),
      ]),
      imageHeight: 2400,
    );
    expect(result.sender, 'MAXIS');
    expect(result.message, 'Your bill of RM88.00 is due on 25 Oct.');
  });

  test('numbers in the message body are not taken as the sender', () {
    final result = ScreenshotParser.parse(
      _screen([
        (900, 'Call 03-1234 5678 now to claim RM500'),
        (950, 'Account 1234567890'),
      ]),
      imageHeight: 2400,
    );
    expect(result.sender, isEmpty);
    expect(result.message, 'Call 03-1234 5678 now to claim RM500 Account 1234567890');
  });

  test('empty screenshot', () {
    final result = ScreenshotParser.parse(const [], imageHeight: 2400);
    expect(result.sender, isEmpty);
    expect(result.message, isEmpty);
  });
}
