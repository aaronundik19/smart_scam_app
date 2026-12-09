import '../data/demo_scam_numbers.dart';
import '../data/detection_keywords.dart';
import '../models/scam_report.dart';

/// A phrase found in several reported messages. It is only a candidate:
/// patterns must be reviewed before they are added to detection
/// ("ADAPTIVE KEYWORD UPDATE", future development).
class CandidatePhrase {
  const CandidatePhrase({required this.phrase, required this.reportCount});

  final String phrase;

  /// Number of different reported messages containing the phrase.
  final int reportCount;
}

/// The report database: demo scam numbers plus reports made on this device.
class ReportDatabase {
  const ReportDatabase({
    this.reports = const [],
    this.demoNumbers = demoScamNumbers,
  });

  /// "PHONE_REPORT_HIGH_RISK_THRESHOLD".
  static const highRiskThreshold = 3;

  /// "pattern_threshold": similar reports needed for a candidate phrase.
  static const patternThreshold = 3;

  /// "blacklist_threshold": verified reports before blacklist review.
  static const blacklistThreshold = 5;

  final List<ScamReport> reports;
  final List<ScamNumberRecord> demoNumbers;

  ScamNumberRecord? demoRecord(String sender) {
    for (final record in demoNumbers) {
      if (record.number == sender) return record;
    }
    return null;
  }

  /// "accepted_report_count": demo reports plus User Reported and Verified
  /// reports, one per reporter. Manual Verification and Rejected reports are
  /// excluded.
  int acceptedReportCount(String sender) {
    if (sender.isEmpty) return 0;
    final reporters = {
      for (final r in reports)
        if (r.sender == sender && r.status.isAccepted) r.reporterId,
    };
    return (demoRecord(sender)?.reports ?? 0) + reporters.length;
  }

  /// "verified_report_count": the curated demo database plus reports
  /// confirmed by an administrator.
  int verifiedReportCount(String sender) {
    if (sender.isEmpty) return 0;
    final verified = reports
        .where((r) => r.sender == sender && r.status == ReportStatus.verified)
        .length;
    return (demoRecord(sender)?.reports ?? 0) + verified;
  }

  /// "REQUEST administrative review" for the blacklist.
  bool needsBlacklistReview(String sender) =>
      verifiedReportCount(sender) >= blacklistThreshold;

  /// The existing report by [reporterId] for [sender], used to stop
  /// duplicate reports.
  ScamReport? existingReport(String reporterId, String sender) {
    for (final r in reports) {
      if (r.reporterId == reporterId &&
          r.sender == sender &&
          r.status != ReportStatus.rejected) {
        return r;
      }
    }
    return null;
  }

  /// Phrases that appear in at least [patternThreshold] accepted reports and
  /// are not already keywords. They are shown for review, not used in
  /// scoring.
  List<CandidatePhrase> get candidatePhrases {
    final reported = reports.where((r) => r.status.isAccepted).toList();
    if (reported.length < patternThreshold) return const [];

    final messagesWith = <String, Set<int>>{};
    for (var i = 0; i < reported.length; i++) {
      for (final phrase in _phrases(reported[i].message)) {
        (messagesWith[phrase] ??= {}).add(i);
      }
    }

    final frequent = {
      for (final entry in messagesWith.entries)
        if (entry.value.length >= patternThreshold &&
            !_knownKeywords.contains(entry.key))
          entry.key: entry.value.length,
    };

    // Keep the longest version of overlapping phrases.
    final candidates = [
      for (final entry in frequent.entries)
        if (!frequent.entries.any((other) =>
            other.key.length > entry.key.length &&
            other.key.contains(entry.key) &&
            other.value >= entry.value))
          CandidatePhrase(phrase: entry.key, reportCount: entry.value),
    ]..sort((a, b) {
        final byCount = b.reportCount.compareTo(a.reportCount);
        return byCount != 0 ? byCount : b.phrase.length.compareTo(a.phrase.length);
      });
    return candidates.take(20).toList();
  }

  /// Distinct 2-4 word phrases in [message], ignoring numbers and phrases
  /// made only of common words.
  static Set<String> _phrases(String message) {
    final words = message
        .toLowerCase()
        .replaceAll('[.]', '.')
        .split(RegExp(r"[^a-z0-9']+"))
        .where((w) => w.isNotEmpty)
        .toList();
    final phrases = <String>{};
    for (var n = 2; n <= 4; n++) {
      for (var i = 0; i + n <= words.length; i++) {
        final gram = words.sublist(i, i + n);
        if (gram.any((w) => RegExp(r'\d').hasMatch(w))) continue;
        if (_stopWords.contains(gram.first) || _stopWords.contains(gram.last)) {
          continue;
        }
        if (gram.where((w) => !_stopWords.contains(w) && w.length >= 3).isEmpty) {
          continue;
        }
        phrases.add(gram.join(' '));
      }
    }
    return phrases;
  }

  static final Set<String> _knownKeywords = {
    ...DetectionKeywords.urgency,
    ...DetectionKeywords.authority,
    ...DetectionKeywords.financial,
    ...DetectionKeywords.personalInfo,
    ...DetectionKeywords.investment,
    ...DetectionKeywords.parcel,
    ...DetectionKeywords.job,
    ...DetectionKeywords.prize,
    ...DetectionKeywords.threat,
    ...DetectionKeywords.familyImpersonation,
    ...DetectionKeywords.appInstall,
  };

  static const _stopWords = {
    'a', 'an', 'and', 'are', 'as', 'at', 'be', 'by', 'can', 'for', 'from',
    'has', 'have', 'i', 'if', 'in', 'is', 'it', 'its', 'me', 'my', 'of', 'on',
    'or', 'our', 'please', 'so', 'that', 'the', 'this', 'to', 'us', 'was',
    'we', 'were', 'will', 'with', 'you', 'your', "you're", 'ada', 'akan',
    'anda', 'atau', 'dan', 'dari', 'dengan', 'di', 'ini', 'itu', 'ke',
    'kami', 'pada', 'saya', 'sila', 'telah', 'untuk', 'yang',
  };
}
