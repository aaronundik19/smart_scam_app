import 'sender_id.dart';

/// One line of text found in a screenshot, with its position in pixels.
class OcrLine {
  const OcrLine(
    this.text, {
    required this.top,
    required this.bottom,
    this.left = 0,
  });

  final String text;
  final double top;
  final double bottom;
  final double left;
}

class ScreenshotText {
  const ScreenshotText({
    required this.sender,
    required this.message,
    required this.extractedText,
    this.channel,
  });

  /// "extracted_sender"; empty if none was found.
  final String sender;

  /// Cleaned message body used to auto-fill the message field.
  final String message;

  /// All recognised text before cleaning ("extracted_text").
  final String extractedText;

  /// SMS or WhatsApp, guessed from the app's interface text; `null` if
  /// unclear.
  final MessageChannel? channel;
}

/// "Screenshot Text Extraction" from the detection pseudocode: finds the
/// sender in the header of an SMS or chat screenshot and cleans the message
/// body.
class ScreenshotParser {
  /// The status bar (clock, carrier, battery) is above this share of the
  /// screen height.
  static const statusBarEnd = 0.05;

  /// The conversation header (sender) is above this share of the height.
  static const headerEnd = 0.22;

  static ScreenshotText parse(List<OcrLine> lines, {required double imageHeight}) {
    // SORT recognised lines by vertical, then horizontal position.
    final sorted = [...lines]..sort((a, b) => (a.top - b.top).abs() < 8
        ? a.left.compareTo(b.left)
        : a.top.compareTo(b.top));
    final extracted = sorted.map((l) => l.text).join('\n');

    // DETECT sender from top header area of screenshot
    final header = [
      for (final line in sorted)
        if (line.top >= imageHeight * statusBarEnd &&
            line.top < imageHeight * headerEnd)
          line,
    ];
    final senderLine = _pickSender(header);
    final sender = senderLine == null ? '' : _cleanSender(senderLine.text);

    // CLEAN extracted_text
    final body = <String>[];
    for (final line in sorted) {
      if (identical(line, senderLine)) continue;
      if (line.top < imageHeight * statusBarEnd) continue;
      if (senderLine != null && line.bottom <= senderLine.bottom) continue;
      final cleaned = _cleanLine(line.text, sender);
      if (cleaned.isNotEmpty) body.add(cleaned);
    }

    return ScreenshotText(
      sender: sender,
      message: body.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
      extractedText: extracted,
      channel: _channel(extracted.toLowerCase()),
    );
  }

  static MessageChannel? _channel(String text) {
    if (text.contains('whatsapp') || text.contains('end-to-end encrypted')) {
      return MessageChannel.whatsapp;
    }
    if (RegExp(r'texting with|sms|mms|text message|rcs chat').hasMatch(text)) {
      return MessageChannel.sms;
    }
    return null;
  }

  /// Prefers phone numbers and short codes, then sender IDs such as "MAXIS",
  /// then any other name in the header.
  static OcrLine? _pickSender(List<OcrLine> header) {
    final candidates = [
      for (final line in header)
        if (!_isInterfaceText(line.text) &&
            !_isRejectedCandidate(line.text) &&
            _cleanSender(line.text).isNotEmpty)
          line,
    ];
    for (final test in [_isPhoneOrShortcode, _isSenderId, _isName]) {
      for (final line in candidates) {
        if (test(_cleanSender(line.text))) return line;
      }
    }
    return null;
  }

  /// REJECT candidates containing a billing sentence, an account number
  /// label or a transaction reference.
  static bool _isRejectedCandidate(String text) {
    final t = text.toLowerCase();
    return RegExp(r'\b(?:rm|myr)\s?\d').hasMatch(t) ||
        RegExp(r'\b(?:account|akaun|a/c|acc|ref|reference|txn|transaction|'
                r'invoice|bill|bil)\b')
            .hasMatch(t) ||
        t.split(RegExp(r'\s+')).length > 4;
  }

  static String _cleanSender(String text) => text
      .replaceAll(RegExp(r'^[\s<←‹>»•·]+|[\s>»•·]+$'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _isPhoneOrShortcode(String text) {
    if (SenderId.normalizePhone(text) != null) return true;
    final digits = text.replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^\d{3,6}$').hasMatch(digits);
  }

  static bool _isSenderId(String text) =>
      RegExp(r'^[A-Z0-9&][A-Z0-9& -]{2,14}$').hasMatch(text) &&
      RegExp('[A-Z]').hasMatch(text) &&
      !_networkWords.contains(text.toUpperCase());

  static bool _isName(String text) =>
      text.length >= 2 &&
      text.length <= 30 &&
      RegExp(r'^[A-Za-z0-9+]').hasMatch(text) &&
      !RegExp(r'[.!?]$').hasMatch(text) &&
      text.split(' ').length <= 4;

  static String _cleanLine(String text, String sender) {
    var line = text.trim();
    if (line.isEmpty || _isInterfaceText(line)) return '';
    if (sender.isNotEmpty) {
      // REMOVE detected sender from message body
      if (line.toLowerCase() == sender.toLowerCase()) return '';
      if (sender.length >= 5) line = line.replaceAll(sender, ' ').trim();
    }
    for (final phrase in _interfacePhrases) {
      line = line.replaceAll(RegExp(RegExp.escape(phrase), caseSensitive: false), ' ');
    }
    return line.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Whole lines that belong to the phone's interface, not the message:
  /// times, dates, "Texting with ...", "RCS chat", status labels and so on.
  static bool _isInterfaceText(String text) {
    final t = text.trim().toLowerCase();
    if (t.isEmpty) return true;
    if (_time.hasMatch(t) || _date.hasMatch(t) || _battery.hasMatch(t)) {
      return true;
    }
    if (_networkWords.contains(t.toUpperCase())) return true;
    if (t.startsWith('texting with') ||
        t.startsWith('rcs chat') ||
        t.startsWith('chatting with') ||
        t.startsWith('sms with')) {
      return true;
    }
    return _interfaceLines.contains(t);
  }

  static const _clock = r'\d{1,2}[:.]\d{2}\s?(?:[ap]\.?\s?m\.?)?'
      r'(?:\s*[·•]\s*(?:sms|mms|rcs))?';
  static const _month = '(?:jan|feb|mar|mac|apr|may|mei|jun|jul|aug|ogo|sep|'
      'oct|okt|nov|dec|dis)[a-z]*';
  static final _time = RegExp(
      r'^(?:(?:today|yesterday|now|semalam|hari ini)[\s,·]*)?' '$_clock\$');
  static final _date = RegExp(
      r'^(?:(?:mon|tue|wed|thu|fri|sat|sun|isn|sel|rab|kha|jum|sab|ahd)'
      r'[a-z]*,?\s*)?'
      r'(?:\d{1,2}[\s/.-](?:\d{1,2}|' '$_month' r')(?:[\s/.-]\d{2,4})?|'
      '$_month' r'\s\d{1,2}(?:,?\s\d{4})?)'
      r'(?:[\s,·•]+' '$_clock' r')?$');
  static final _battery = RegExp(r'^\d{1,3}\s?%$');

  static const _networkWords = {
    '4G', '5G', 'LTE', 'VOLTE', 'VO LTE', '4G+', 'H+', 'WIFI', 'WI-FI', 'SMS',
    'MMS', 'RCS',
  };

  static const _interfaceLines = {
    'today', 'yesterday', 'now', 'just now', 'hari ini', 'semalam',
    'delivered', 'read', 'seen', 'sent', 'sending', 'failed',
    'text message', 'chat message', 'sms/mms', 'rcs message', 'imessage',
    'messages', 'message', 'details', 'back', 'search', 'call', 'video call',
    'type a message', 'text message…', 'text message...', 'send', 'learn more',
    'mark as read', 'reply', 'copy', 'block', 'report spam', 'report junk',
    'end-to-end encrypted', 'encrypted', 'this sender is not in your contacts',
    'add contact', 'not spam', 'spam',
  };

  /// Phrases removed from inside lines ("learn more" and system text).
  static const _interfacePhrases = [
    'Learn more',
    'RCS chat',
    'Texting with',
    'Text message',
    'Chat message',
    'This sender is not in your contacts',
  ];
}
