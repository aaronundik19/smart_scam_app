import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/learning_content.dart';
import '../../services/scam_detector.dart';
import '../../services/screenshot_reader.dart';
import '../../services/sender_id.dart';
import '../../services/share_receiver.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/risk_style.dart';
import '../learn/safety_tips_screen.dart';
import '../profile/report_screen.dart';
import 'scan_explanation_screen.dart';

/// Prototype page 6 ("Scan Message" and "Upload Screenshot"). The message is
/// typed, pasted, shared from another app or read from a screenshot, then
/// analysed. Risky results lead to "Learn Why"; low-risk ones to safe
/// communication advice (system flow diagram).
class MessageDetectorScreen extends StatefulWidget {
  const MessageDetectorScreen({
    super.key,
    this.initialMessage,
    this.autoScan = false,
  });

  /// Pre-filled message, e.g. text shared from another app.
  final String? initialMessage;

  /// Scans [initialMessage] as soon as the screen opens.
  final bool autoScan;

  @override
  State<MessageDetectorScreen> createState() => _MessageDetectorScreenState();
}

class _MessageDetectorScreenState extends State<MessageDetectorScreen> {
  final _sender = TextEditingController();
  final _message = TextEditingController();
  MessageChannel _channel = MessageChannel.sms;
  ScanResult? _result;
  String? _error;
  int _exampleIndex = 0;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMessage;
    if (initial == null) return;
    _message.text = initial;
    if (widget.autoScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scan();
      });
    }
  }

  @override
  void dispose() {
    _sender.dispose();
    _message.dispose();
    super.dispose();
  }

  void _clearResult() => setState(() {
        _result = null;
        _error = null;
      });

  void _scan() {
    final text = _message.text.trim();
    if (text.isEmpty) {
      setState(() {
        _error = 'Please enter a message';
        _result = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    final app = AppStateScope.read(context);
    setState(() {
      _error = null;
      _result = app.detector.analyse(
        text,
        sender: _sender.text,
        channel: _channel,
      );
    });
    app.recordScan();
  }

  /// "ExtractScreenshotText".
  Future<void> _uploadScreenshot() async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    if (!ScreenshotReader.isSupported) {
      say('Screenshot extraction is unavailable here. Type or paste the '
          'message instead.');
      return;
    }
    setState(() => _reading = true);
    try {
      final extracted = await ScreenshotReader.pickAndRead();
      if (extracted == null) return;
      if (extracted.message.isEmpty && extracted.sender.isEmpty) {
        say('No readable text detected');
        return;
      }
      setState(() {
        // AUTO FILL sender_or_phone_number and message_text
        _sender.text = extracted.sender;
        _message.text = extracted.message;
        _channel = extracted.channel ?? _channel;
        _result = null;
        _error = null;
      });
      say(extracted.sender.isEmpty
          ? 'Please verify or enter the sender, then tap Scan Now.'
          : 'Text extracted. Check the sender and message, then tap Scan Now.');
    } on Object {
      say('Could not read the screenshot. Try another image.');
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) return;
    _message.text = text;
    _clearResult();
  }

  void _tryExample() {
    final (sender, message) =
        sampleMessages[_exampleIndex % sampleMessages.length];
    _exampleIndex++;
    _sender.text = sender;
    _message.text = message;
    _channel = MessageChannel.sms;
    _clearResult();
  }

  void _open(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return AppPage(
      title: 'Scam Message Detector',
      children: [
        OutlinedButton.icon(
          onPressed: _reading ? null : _uploadScreenshot,
          icon: _reading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.image_search_rounded),
          label: Text(_reading ? 'Reading screenshot...' : 'Upload Screenshot'),
        ),
        if (ShareReceiver.isSupported) ...[
          const SizedBox(height: 8),
          const Text(
            'Tip: in WhatsApp or Messages, long-press a message and tap '
            'Share > SmartScam to check it here.',
            textAlign: TextAlign.center,
            style: noteStyle,
          ),
        ],
        const SizedBox(height: 20),
        const FieldLabel('Received by'),
        SegmentedButton<MessageChannel>(
          segments: [
            for (final channel in MessageChannel.values)
              ButtonSegment(value: channel, label: Text(channel.label)),
          ],
          selected: {_channel},
          showSelectedIcon: false,
          onSelectionChanged: (selection) {
            setState(() {
              _channel = selection.single;
              _result = null;
            });
          },
        ),
        const SizedBox(height: 16),
        const FieldLabel('Sender / Phone Number (optional)'),
        TextField(
          controller: _sender,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'e.g. 66628, 80000 MAXIS or 012-345 6789',
          ),
          onChanged: (_) => _clearResult(),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Message'),
        TextField(
          controller: _message,
          minLines: 5,
          maxLines: 10,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Paste your message here...',
            errorText: _error,
          ),
          onChanged: (_) {
            if (_result != null) _clearResult();
          },
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste_rounded, size: 18),
              label: const Text('Paste'),
            ),
            TextButton.icon(
              onPressed: _tryExample,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Try an example'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: _scan, child: const Text('Scan Now')),
        if (result != null) ...[
          const SizedBox(height: 24),
          _ResultCard(result: result),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _open(ScanExplanationScreen(
              result: result,
              message: _message.text,
              senderInput: _sender.text,
            )),
            child: const Text('Learn Why'),
          ),
          if (!result.isSuspicious) ...[
            const SizedBox(height: 20),
            const SectionHeading('Safe communication advice'),
            const BulletList(safeCommunicationAdvice),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _open(const SafetyTipsScreen()),
              child: const Text('View Safety Tips'),
            ),
          ],
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: () => _open(ReportScreen(
                initialSender: _sender.text,
                initialMessage: _message.text,
                scan: result,
              )),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: Text(reportActionLabel(result.referenceVerified)),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'Messages and screenshots are checked on your phone and are never '
          'saved or sent.',
          textAlign: TextAlign.center,
          style: noteStyle,
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final keywords = result.keywords();
    final type = result.displayType;
    return AlertCard(
      kind: result.classification.alertKind,
      title: result.classification.headline,
      message: [
        'Risk score: ${result.totalRisk} (${result.classification.label})',
        'Sender: ${describeSender(result)}',
        if (type != null) 'Type: $type',
        if (keywords.isNotEmpty && result.isSuspicious)
          'Suspicious keywords: ${keywords.join(', ')}.',
        '',
        result.safetyRecommendation,
      ].join('\n'),
    );
  }
}
