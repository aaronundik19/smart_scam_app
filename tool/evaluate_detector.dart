// Measures how well the scam detector performs on a labelled dataset.
//
// Usage:
//   dart run tool/evaluate_detector.dart [file] [--with-sender]
//       [--channel=sms|whatsapp|other] [--show=10]
//
// The file can be:
//   * CSV with a header-less `label,message` per line (quotes allowed),
//   * CSV with `label,sender,message` per line when --with-sender is given, or
//   * tab-separated `label<TAB>message`, like the UCI SMS Spam Collection.
// Labels scam/spam/smishing/fraud/1 count as scam; safe/ham/legit/0 as safe.
// A message counts as flagged when it is classified Suspicious or Scam
// Detected. Lines starting with # are ignored.

import 'dart:io';

import 'package:smart_scam_app/services/scam_detector.dart';
import 'package:smart_scam_app/services/sender_id.dart';

const _scamLabels = {'scam', 'spam', 'smishing', 'fraud', '1'};
const _safeLabels = {'safe', 'ham', 'legit', 'legitimate', '0'};

void main(List<String> args) {
  final options = {
    for (final a in args.where((a) => a.startsWith('--')))
      a.substring(2).split('=').first: a.contains('=') ? a.split('=').last : '',
  };
  final path = args.firstWhere(
    (a) => !a.startsWith('--'),
    orElse: () => 'tool/sample_messages.csv',
  );
  final withSender = options.containsKey('with-sender');
  final channel = MessageChannel.fromName(options['channel']);
  final show = int.tryParse(options['show'] ?? '') ?? 10;

  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('File not found: $path');
    exit(1);
  }

  const detector = ScamDetector();
  var tp = 0, fp = 0, tn = 0, fn = 0, skipped = 0;
  final classes = {for (final c in Classification.values) c: 0};
  final missed = <String>[];
  final falseAlarms = <String>[];

  for (final line in file.readAsLinesSync()) {
    if (line.trim().isEmpty || line.startsWith('#')) continue;
    final row = _parseRow(line, withSender: withSender);
    if (row == null) {
      skipped++;
      continue;
    }
    final (label, sender, message) = row;
    final isScam = _scamLabels.contains(label);
    if (!isScam && !_safeLabels.contains(label)) {
      skipped++;
      continue;
    }
    final result = detector.analyse(message, sender: sender, channel: channel);
    classes[result.classification] = classes[result.classification]! + 1;
    final flagged = result.isSuspicious;
    final summary = '[${result.classification.label}, ${result.totalRisk}] '
        '${sender.isEmpty ? '' : '($sender) '}$message';
    if (isScam && flagged) tp++;
    if (isScam && !flagged) {
      fn++;
      missed.add(summary);
    }
    if (!isScam && flagged) {
      fp++;
      falseAlarms.add(summary);
    }
    if (!isScam && !flagged) tn++;
  }

  final total = tp + fp + tn + fn;
  if (total == 0) {
    stderr.writeln('No labelled messages found in $path');
    exit(1);
  }
  double ratio(int a, int b) => b == 0 ? 0 : a / b;
  final precision = ratio(tp, tp + fp);
  final recall = ratio(tp, tp + fn);
  final f1 = precision + recall == 0
      ? 0.0
      : 2 * precision * recall / (precision + recall);
  String pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

  stdout
    ..writeln('Dataset:   $path (channel: ${channel.label})')
    ..writeln('Messages:  $total (${tp + fn} scam, ${tn + fp} safe)'
        '${skipped > 0 ? ', $skipped skipped' : ''}')
    ..writeln('Flagged:   Suspicious (${ScamDetector.suspiciousThreshold}+ points) '
        'or Scam Detected (${ScamDetector.scamThreshold}+ points)')
    ..writeln('Results:   ${[for (final e in classes.entries) '${e.key.label} ${e.value}'].join(', ')}')
    ..writeln()
    ..writeln('                 Flagged          Low Risk')
    ..writeln('Actual scam      ${'$tp'.padRight(17)}$fn')
    ..writeln('Actual safe      ${'$fp'.padRight(17)}$tn')
    ..writeln()
    ..writeln('Accuracy:  ${pct(ratio(tp + tn, total))}')
    ..writeln('Precision: ${pct(precision)}  (flagged messages that were scams)')
    ..writeln('Recall:    ${pct(recall)}  (scams that were caught)')
    ..writeln('F1 score:  ${pct(f1)}');

  void list(String title, List<String> items) {
    if (items.isEmpty || show == 0) return;
    stdout
      ..writeln()
      ..writeln('$title (showing ${items.length < show ? items.length : show}'
          ' of ${items.length}):');
    for (final item in items.take(show)) {
      stdout.writeln('  $item');
    }
  }

  list('Missed scams', missed);
  list('False alarms', falseAlarms);
}

(String, String, String)? _parseRow(String line, {required bool withSender}) {
  if (line.contains('\t')) {
    final i = line.indexOf('\t');
    return (line.substring(0, i).trim().toLowerCase(), '', line.substring(i + 1));
  }
  final comma = line.indexOf(',');
  if (comma < 0) return null;
  final label = line.substring(0, comma).trim().toLowerCase();
  var rest = line.substring(comma + 1).trim();
  var sender = '';
  if (withSender) {
    final next = rest.indexOf(',');
    if (next < 0) return null;
    sender = rest.substring(0, next).trim();
    rest = rest.substring(next + 1).trim();
  }
  if (rest.length >= 2 && rest.startsWith('"') && rest.endsWith('"')) {
    rest = rest.substring(1, rest.length - 1).replaceAll('""', '"');
  }
  return (label, sender, rest);
}
