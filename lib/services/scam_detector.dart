import '../data/detection_keywords.dart';
import '../data/sender_directory.dart';
import '../models/scam_category.dart';
import 'report_database.dart';
import 'sender_id.dart';

/// Scam Detection Support Module, following the project's consolidated
/// detection pseudocode (docs/pseudocode_v3.txt): sender verification,
/// keyword and behaviour analysis, Malaysian SMS safety rules, verified
/// sender protection, number reputation and the final risk thresholds.
///
/// Everything runs on the device; messages are never stored or sent anywhere.
class ScamDetector {
  const ScamDetector({this.database = const ReportDatabase()});

  final ReportDatabase database;

  /// "LOW_RISK_MAX".
  static const lowRiskMax = 4;

  /// "SUSPICIOUS_MIN".
  static const suspiciousThreshold = 5;

  /// "SCAM_DETECTED_MIN".
  static const scamThreshold = 9;

  /// Highest preliminary score for a verified sender with no strong risk
  /// indicators ("ApplyVerifiedSenderProtection").
  static const verifiedSenderCap = 3;

  ScanResult analyse(
    String messageText, {
    String sender = '',
    MessageChannel channel = MessageChannel.sms,
  }) {
    // NORMALISE message_text for pattern matching (and treat "example[.]com"
    // as a link).
    final text = messageText.toLowerCase().replaceAll('[.]', '.');
    final senderId = SenderId.normalize(sender);
    final match = SenderId.lookup(senderId);

    final scores = {for (final c in ScoreComponent.values) c: 0};
    final reasons = <DetectionReason>[];
    final signals = <ScanSignal>{};
    void add(
      ScoreComponent component,
      int points,
      String title,
      String explanation, {
      List<String> matches = const [],
      bool? warning,
    }) {
      scores[component] = scores[component]! + points;
      reasons.add(DetectionReason(
        title: title,
        explanation: explanation,
        points: points,
        component: component,
        matches: [for (final m in matches) _display(m)],
        warning: warning,
      ));
    }

    final urgency = findKeywords(text, DetectionKeywords.urgency);
    final authority = findKeywords(text, DetectionKeywords.authority);
    final financial = findKeywords(text, DetectionKeywords.financial);
    final personalInfo = findKeywords(text, DetectionKeywords.personalInfo);
    final links = _findLinks(text);
    final investment = findKeywords(text, DetectionKeywords.investment);
    final parcel = findKeywords(text, DetectionKeywords.parcel);
    final job = findKeywords(text, DetectionKeywords.job);
    final prize = findKeywords(text, DetectionKeywords.prize);
    final threats = findKeywords(text, DetectionKeywords.threat);
    final family = findKeywords(text, DetectionKeywords.familyImpersonation);
    final appInstall = findKeywords(text, DetectionKeywords.appInstall);
    final organisations = _claimedOrganisations(text, OrganisationKeywords.all);
    final bankClaims = _claimedOrganisations(text, OrganisationKeywords.bank);
    final telcoOrGovernmentClaims = _claimedOrganisations(text, [
      ...OrganisationKeywords.telco,
      ...OrganisationKeywords.government,
    ]);
    final phoneNumbers = _phoneNumbers(text);
    // DetectCallbackRequest: a phone number together with a request to call
    // or contact it. Account numbers and references do not count.
    final callbackRequests = findKeywords(text, callbackPhrases).isNotEmpty
        ? phoneNumbers
        : const <String>[];
    final requestsPersonalInfo =
        personalInfo.isNotEmpty && _requestsDetails(text);

    // MODULE 6: Malaysian sender verification
    final SenderTrust trust;
    if (senderId.isEmpty) {
      trust = SenderTrust.notProvided;
    } else if (!match.isEmpty) {
      trust = match.trust;
    } else if (SenderId.isNormalMobile(senderId) && organisations.isNotEmpty) {
      trust = SenderTrust.untrusted;
    } else {
      trust = SenderTrust.unknown;
    }
    final referenceVerified = trust.isOfficial;
    if (organisations.isNotEmpty) signals.add(ScanSignal.organisationClaim);

    if (match.isAmbiguous) {
      add(
        ScoreComponent.check,
        0,
        'Shared or ambiguous sender identifier',
        'This identifier is listed for ${match.organisationLabel}, so the '
            'sender cannot be confirmed.',
        warning: true,
      );
    } else if (trust == SenderTrust.referencePending) {
      final organisation = match.organisationLabel.isEmpty
          ? 'an organisation'
          : match.organisationLabel;
      add(
        ScoreComponent.check,
        0,
        'Sender matches a reference pending verification',
        match.isReportingContact
            ? '$organisation is a reporting hotline. It is not an '
                'authenticated SMS sender.'
            : 'Listed for $organisation in the sender reference database, '
                'but the listing has not been verified from an official '
                'source yet.',
        warning: true,
      );
    }
    if (trust.isUnverifiedSender) {
      add(
        ScoreComponent.baseline,
        1,
        trust == SenderTrust.notProvided
            ? 'Sender not provided'
            : 'Sender could not be verified',
        trust == SenderTrust.notProvided
            ? 'Add the sender or phone number for a more accurate check.'
            : 'This sender is not in the Malaysian sender reference database.',
      );
    }

    // MODULE 8: Keyword based risk analysis
    if (urgency.isNotEmpty) {
      signals.add(ScanSignal.urgency);
      add(ScoreComponent.content, 2, 'Urgent or time sensitive language detected',
          'Scammers rush you so you act before you check.', matches: urgency);
    }
    if (authority.isNotEmpty) {
      signals.add(ScanSignal.authority);
      add(
        ScoreComponent.content,
        referenceVerified ? 1 : 2,
        'Organisation or authority terms detected',
        'Scammers pretend to be banks, telcos, couriers or government '
            'agencies because people trust them.',
        matches: authority,
      );
    }
    if (financial.isNotEmpty) {
      signals.add(ScanSignal.financial);
      add(ScoreComponent.content, 2, 'Financial or reward related terms detected',
          'Money, prizes, bills and payments are the usual goal of a scam.',
          matches: financial);
    }
    if (personalInfo.isNotEmpty) {
      signals.add(ScanSignal.personalInfo);
      add(
        ScoreComponent.content,
        3,
        'Sensitive information request detected',
        'Real organisations never ask for your OTP, PIN, password or IC '
            'number by message or call.',
        matches: personalInfo,
      );
    }
    if (links.isNotEmpty) {
      signals.add(ScanSignal.link);
      add(ScoreComponent.content, 3, 'External or shortened link detected',
          'Links can lead to fake login pages or download malware.',
          matches: links);
    }
    if (investment.isNotEmpty) {
      signals.add(ScanSignal.investment);
      add(
        ScoreComponent.content,
        4,
        'Investment related risk indicators detected',
        'Promises of profit, crypto or trading signals are common in '
            'investment scams.',
        matches: investment,
      );
    }
    if (parcel.isNotEmpty) {
      signals.add(ScanSignal.parcel);
      add(
        ScoreComponent.content,
        3,
        'Parcel delivery indicators detected',
        'Fake delivery and customs messages are used to steal details or to '
            'start Macau scams.',
        matches: parcel,
      );
    }
    // Kept from version 2: job, prize, threat, family and app install groups.
    if (job.isNotEmpty) {
      signals.add(ScanSignal.job);
      add(ScoreComponent.content, 3, 'Job offer or easy income indicator detected',
          'Easy-money jobs that need a deposit or a private chat are a common '
              'scam.',
          matches: job);
    }
    if (prize.isNotEmpty) {
      signals.add(ScanSignal.prize);
      add(ScoreComponent.content, 3, 'Prize or reward claim indicator detected',
          "If you never entered a contest, you can't win it.", matches: prize);
    }
    if (threats.isNotEmpty) {
      signals.add(ScanSignal.threat);
      add(
        ScoreComponent.content,
        3,
        'Threat or legal pressure detected',
        'Threats of arrest, legal action or a blocked account are used to '
            'scare you into acting without checking.',
        matches: threats,
      );
    }
    if (family.isNotEmpty) {
      signals.add(ScanSignal.familyImpersonation);
      add(
        ScoreComponent.content,
        3,
        'Family or friend impersonation indicator detected',
        'Scammers pretend to be a family member or friend with a "new number" '
            'and then ask for money. Call the person on their old number first.',
        matches: family,
      );
    }
    if (appInstall.isNotEmpty) {
      signals.add(ScanSignal.appInstall);
      add(
        ScoreComponent.content,
        3,
        'App install or remote access request detected',
        'Apps sent through links (.apk files) and screen-sharing tools let '
            'scammers read your OTPs and control your banking apps.',
        matches: appInstall,
      );
    }
    if (requestsPersonalInfo) signals.add(ScanSignal.personalInfoRequest);
    if (callbackRequests.isNotEmpty) signals.add(ScanSignal.callbackRequest);

    // MODULE 10: Malaysian SMS safety rules
    final smsPolicyWarning = channel == MessageChannel.sms &&
        (links.isNotEmpty || callbackRequests.isNotEmpty || requestsPersonalInfo);
    if (smsPolicyWarning) {
      signals.add(ScanSignal.smsPolicy);
      add(
        ScoreComponent.check,
        0,
        'SMS contains content restricted under Malaysian anti-smishing rules',
        'SMS from organisations in Malaysia should not contain links, numbers '
            'to call back or requests for personal information. This raises '
            'the risk but does not prove fraud on its own.',
        matches: [...links, ...callbackRequests],
        warning: true,
      );
    }

    // MODULE 9: Behaviour based analysis. Kept from version 2: also applies
    // when the sender is "Not Provided", and threats count as pressure.
    var impersonation = false;
    if (trust.isUnverifiedSender) {
      if (organisations.isNotEmpty &&
          (urgency.isNotEmpty || threats.isNotEmpty)) {
        impersonation = true;
        add(
          ScoreComponent.behaviour,
          2,
          'Possible impersonation with urgent pressure',
          'An unverified sender claiming to be an organisation and using '
              'urgent or threatening language is a classic impersonation '
              'pattern.',
        );
      }
      if (links.isNotEmpty) {
        add(ScoreComponent.behaviour, 3,
            'Unverified sender included an external link',
            'Links from unverified senders should not be opened.');
      }
      if (requestsPersonalInfo) {
        add(
          ScoreComponent.behaviour,
          3,
          'Unverified sender requested sensitive information',
          'Never send codes, passwords or personal details to an unverified '
              'sender.',
        );
      }
    }
    // Only for Untrusted senders, so a listed number in mobile format is
    // never flagged as impersonation.
    if (trust == SenderTrust.untrusted && bankClaims.isNotEmpty) {
      impersonation = true;
      add(
        ScoreComponent.behaviour,
        5,
        'Bank claim from an unverified mobile sender',
        'Malaysian banks send SMS from short codes, not personal mobile '
            'numbers.',
        matches: bankClaims,
      );
    }
    if (trust == SenderTrust.untrusted && telcoOrGovernmentClaims.isNotEmpty) {
      impersonation = true;
      add(
        ScoreComponent.behaviour,
        4,
        'Organisation claim from an unverified sender',
        'Telcos and government agencies do not contact you from personal '
            'mobile numbers.',
        matches: telcoOrGovernmentClaims,
      );
    }
    if (impersonation) signals.add(ScanSignal.impersonation);

    // Kept from version 2: a phone number in the message that has been
    // reported.
    final reportedCallbacks = [
      for (final number in phoneNumbers)
        if (_isReportedNumber(SenderId.normalize(number), senderId)) number,
    ];
    if (reportedCallbacks.isNotEmpty) {
      signals.add(ScanSignal.reportedCallback);
      add(
        ScoreComponent.behaviour,
        3,
        'Message asks you to contact a reported number',
        'A phone number in this message has been reported as a scam number.',
        matches: reportedCallbacks,
      );
    }

    // MODULE 13: Phone number reputation
    final reportCount =
        referenceVerified ? 0 : database.acceptedReportCount(senderId);
    if (reportCount > 0) {
      signals.add(ScanSignal.reportedSender);
      add(
        ScoreComponent.number,
        reportCount * 2,
        'Sender has been reported $reportCount '
            '${reportCount == 1 ? 'time' : 'times'}',
        'User reports link this number to scams.',
      );
    }

    final strongRisk = smsPolicyWarning ||
        requestsPersonalInfo ||
        links.isNotEmpty ||
        investment.isNotEmpty;

    // MODULE 11: Official reference protection
    if (referenceVerified && !strongRisk) {
      final preliminary = scores[ScoreComponent.content]! +
          scores[ScoreComponent.behaviour]! +
          scores[ScoreComponent.baseline]!;
      add(
        ScoreComponent.officialLimit,
        preliminary > verifiedSenderCap ? verifiedSenderCap - preliminary : 0,
        'Sender reference matched and no strong scam indicators detected',
        'The sender matches a verified reference and the message has no '
            'links, requests for details or investment offers. A matching '
            'sender ID alone does not prove who sent it.',
        warning: false,
      );
    }

    // MODULE 14: Final classification
    final total = scores.values.fold<int>(0, (sum, v) => sum + v);
    var classification = total >= scamThreshold
        ? Classification.scamDetected
        : total >= suspiciousThreshold
            ? Classification.suspicious
            : Classification.lowRisk;
    // Safety warnings take priority over low scores.
    if ((smsPolicyWarning || impersonation) &&
        classification == Classification.lowRisk) {
      classification = Classification.suspicious;
    }

    // MODULE 12: Detected message type
    final detectedType = _detectedType(
      text,
      trust,
      strongRisk: strongRisk,
      claimsOrganisation: organisations.isNotEmpty,
    );

    reasons.sort((a, b) => b.points.compareTo(a.points));
    return ScanResult(
      classification: classification,
      totalRisk: total,
      scores: Map.unmodifiable(scores),
      sender: senderId,
      senderMatch: match,
      senderTrust: trust,
      channel: channel,
      detectedType: detectedType,
      reasons: reasons,
      signals: signals,
      reportCount: reportCount,
      blacklistReview:
          !referenceVerified && database.needsBlacklistReview(senderId),
    );
  }

  static String _detectedType(
    String text,
    SenderTrust trust, {
    required bool strongRisk,
    required bool claimsOrganisation,
  }) {
    bool has(List<String> words) => findKeywords(text, words).isNotEmpty;
    if (trust.isOfficial) {
      if (strongRisk) return 'Official Sender Requires Verification';
      switch (trust) {
        case SenderTrust.officialBank:
          return has(TypeKeywords.officialBanking)
              ? 'Official Banking Notice'
              : 'Official Bank Notice';
        case SenderTrust.officialTelco:
          return has(TypeKeywords.officialTelco)
              ? 'Official Telco Notice'
              : 'Official Service Notice';
        case SenderTrust.governmentGateway:
          return 'Official Government Notice';
        default:
          if (has(TypeKeywords.verifiedPaymentConfirmation)) {
            return 'Official Payment Confirmation';
          }
          if (has(TypeKeywords.verifiedBilling)) return 'Official Billing Notice';
          if (has(TypeKeywords.verifiedService)) return 'Official Service Notice';
          if (has(TypeKeywords.verifiedPromotion)) {
            return 'Official Promotion Notice';
          }
          if (has(TypeKeywords.verifiedDelivery)) {
            return 'Official Delivery Notice';
          }
          return 'Official Sender Notice';
      }
    }
    // Kept from version 2: app install and family impersonation come first.
    if (has(DetectionKeywords.appInstall)) return 'Malicious App Scam';
    if (has(DetectionKeywords.familyImpersonation)) {
      return 'Family Impersonation Scam';
    }
    if (has(TypeKeywords.otpScam)) return 'OTP Scam';
    if (has(TypeKeywords.investmentScam)) return 'Investment Scam';
    if (has(TypeKeywords.parcelScam)) return 'Parcel Delivery Scam';
    if (has(TypeKeywords.jobScam)) return 'Job Offer Scam';
    if (has(TypeKeywords.prizeScam)) return 'Prize or Reward Scam';
    if (has(TypeKeywords.charityScam)) return 'Charity Scam';
    if (claimsOrganisation) return 'Impersonation Scam';
    if (has(TypeKeywords.financialOrBilling)) {
      return 'Financial or Billing Message';
    }
    return 'Other';
  }

  /// A number in the message that is reported and is neither the sender
  /// (already scored) nor a verified official number.
  bool _isReportedNumber(String number, String sender) =>
      number.isNotEmpty &&
      number != sender &&
      !SenderId.lookup(number).trust.isOfficial &&
      database.acceptedReportCount(number) > 0;

  /// "MessageClaimsOrganisation": organisations from [names] that the
  /// message claims to come from. It starts with the name ("MAYBANK: ..."),
  /// introduces itself ("this is PDRM") or addresses the reader as a
  /// customer ("your account"). A friend writing "I'm at the bank" does not
  /// count.
  static List<String> _claimedOrganisations(String text, List<String> names) {
    final mentioned = findKeywords(text, names);
    if (mentioned.isEmpty) return const [];
    if (findKeywords(text, _customerPhrases).isNotEmpty) return mentioned;
    return [
      for (final name in mentioned)
        if (_introducesItselfAs(text, name)) name,
    ];
  }

  static bool _introducesItselfAs(String text, String name) {
    final escaped = RegExp.escape(name).replaceAll(' ', r'\s+');
    final startsWith =
        RegExp('^[\\s\\[(<]*(?:rm\\s?0(?:\\.00)?\\s*)?$escaped(?![a-z])');
    final introduces = RegExp(
      '(?:this is|ini adalah|ini|we are from|kami dari|calling from|'
      'officer from|pegawai dari|pegawai|on behalf of|bagi pihak)\\s+'
      '(?:the\\s+|pihak\\s+)?$escaped(?![a-z])',
    );
    return startsWith.hasMatch(text) || introduces.hasMatch(text);
  }

  static const _customerPhrases = [
    'your account', 'your card', 'your line', 'your number', 'your bill',
    'your case', 'your parcel', 'your package', 'your tax', 'your ic',
    'your bank account', 'your savings', 'your transaction',
    'dear customer', 'dear valued customer', 'valued customer', 'dear user',
    'akaun anda', 'kad anda', 'talian anda', 'bil anda', 'kes anda',
    'bungkusan anda', 'pelanggan', 'tuan/puan',
  ];

  /// "RequestsSensitiveInformation": personal details plus a request verb,
  /// ignoring safety advice such as "do not share".
  static bool _requestsDetails(String text) {
    var withoutAdvice = text;
    for (final phrase in safetyAdvicePhrases) {
      withoutAdvice = withoutAdvice.replaceAll(phrase, ' ');
    }
    return findKeywords(withoutAdvice, requestPhrases).isNotEmpty;
  }

  /// "ContainsURL": web addresses (with or without http/www), shortened
  /// links and other link indicators.
  static List<String> _findLinks(String text) {
    final found = <String>[];
    for (final m in _webAddress.allMatches(text)) {
      final url = m.group(0)!.replaceAll(RegExp(r'[).,!?]+$'), '');
      if (url.isNotEmpty && !found.contains(url)) found.add(url);
      if (found.length == 4) return found;
    }
    if (found.isEmpty) found.addAll(findKeywords(text, DetectionKeywords.link));
    return found;
  }

  static final _webAddress = RegExp(
    r'(?:https?://|www\.)\S+|'
    r'(?<![@\w.])(?:[a-z0-9-]+\.)+(?:com|net|org|info|xyz|top|site|online|'
    r'click|link|live|shop|vip|club|icu|cc|io|co|ly|me|my|app|gd|at|id)'
    r'(?:/\S*)?\b',
  );

  static final _phoneInText = RegExp(
    r'(?<![\d+])(?:(?:\+?60[\s-]?|0)1\d[\s-]?\d{3,4}[\s-]?\d{4}|'
    r'(?:\+?60[\s-]?|0)[3-9][\s-]?\d{3,4}[\s-]?\d{4}|'
    r'1[\s-]?[38]00[\s-]?\d{2}[\s-]?\d{4})(?!\d)',
  );

  static List<String> _phoneNumbers(String text) =>
      {for (final m in _phoneInText.allMatches(text)) m.group(0)!.trim()}
          .toList();

  static String _display(String match) =>
      RegExp(r'^[a-z]{2,3}$').hasMatch(match) ? match.toUpperCase() : match;
}

/// Returns the [keywords] that appear in lower-case [text]. Words must stand
/// alone ("pin" does not match "pinjam") but may touch numbers ("rm50").
List<String> findKeywords(String text, List<String> keywords) => [
      for (final keyword in keywords)
        if (_keywordPattern(keyword).hasMatch(text)) keyword,
    ];

final _patternCache = <String, RegExp>{};

RegExp _keywordPattern(String keyword) =>
    _patternCache.putIfAbsent(keyword, () {
      final body = RegExp.escape(keyword).replaceAll(' ', r'\s+');
      final start = RegExp('^[a-z]').hasMatch(keyword)
          ? '(?<![a-z])'
          : RegExp(r'^\d').hasMatch(keyword)
              ? r'(?<!\d)'
              : '';
      final end = RegExp(r'[a-z]$').hasMatch(keyword)
          ? 's?(?![a-z])'
          : RegExp(r'\d$').hasMatch(keyword)
              ? r'(?!\d)'
              : '';
      return RegExp('$start$body$end');
    });

enum Classification {
  lowRisk('Low Risk'),
  suspicious('Suspicious'),
  scamDetected('Scam Detected');

  const Classification(this.label);

  final String label;

  static Classification? fromLabel(String label) {
    for (final c in values) {
      if (c.label == label) return c;
    }
    return null;
  }
}

/// Parts of "total_risk": content, behaviour, baseline and number scores,
/// plus the verified sender limit. [check] holds notes that add no points
/// (sender checks and the SMS safety warning).
enum ScoreComponent {
  content('Content'),
  behaviour('Behaviour'),
  baseline('Baseline'),
  number('Number reputation'),
  officialLimit('Verified sender limit'),
  check('Check');

  const ScoreComponent(this.label);

  final String label;
}

/// What a scan found, used to suggest report reasons.
enum ScanSignal {
  urgency,
  authority,
  financial,
  personalInfo,
  personalInfoRequest,
  link,
  callbackRequest,
  investment,
  parcel,
  job,
  prize,
  threat,
  familyImpersonation,
  appInstall,
  organisationClaim,
  impersonation,
  smsPolicy,
  reportedSender,
  reportedCallback,
}

/// One reason behind a verdict, shown on the "Learn Why" screen.
class DetectionReason {
  const DetectionReason({
    required this.title,
    required this.explanation,
    required this.points,
    required this.component,
    this.matches = const [],
    this.warning,
  });

  final String title;
  final String explanation;

  /// Contribution to the risk score.
  final int points;
  final ScoreComponent component;

  /// Words or phrases from the message that triggered this reason.
  final List<String> matches;

  /// Whether this is a warning; defaults to `points > 0`.
  final bool? warning;

  /// Warnings are listed under "Warning signs"; others are reassuring.
  bool get isWarning => warning ?? points > 0;
}

class ScanResult {
  const ScanResult({
    required this.classification,
    required this.totalRisk,
    required this.scores,
    required this.sender,
    required this.senderMatch,
    required this.senderTrust,
    required this.channel,
    required this.detectedType,
    required this.reasons,
    required this.signals,
    required this.reportCount,
    required this.blacklistReview,
  });

  final Classification classification;

  /// "total_risk": the sum of [scores].
  final int totalRisk;
  final Map<ScoreComponent, int> scores;

  /// Normalised sender; empty if not provided.
  final String sender;
  final SenderMatch senderMatch;
  final SenderTrust senderTrust;
  final MessageChannel channel;
  final String detectedType;

  /// Sorted with the highest-scoring reasons first.
  final List<DetectionReason> reasons;
  final Set<ScanSignal> signals;

  /// "accepted_report_count" for the sender.
  final int reportCount;

  /// Sender has enough verified reports to need blacklist review.
  final bool blacklistReview;

  bool get isSuspicious => classification != Classification.lowRisk;

  /// "reference_verified".
  bool get referenceVerified => senderTrust.isOfficial;

  /// The detected type, hidden for ordinary low-risk messages where a scam
  /// type would be misleading.
  String? get displayType =>
      isSuspicious || senderTrust.isOfficial ? detectedType : null;

  /// Lesson to suggest after a risky result.
  ScamCategory? get category {
    if (!isSuspicious) return null;
    return switch (detectedType) {
      'OTP Scam' || 'Malicious App Scam' => ScamCategory.banking,
      'Investment Scam' => ScamCategory.investment,
      'Parcel Delivery Scam' || 'Impersonation Scam' => ScamCategory.authority,
      'Job Offer Scam' => ScamCategory.job,
      'Prize or Reward Scam' => ScamCategory.lottery,
      'Charity Scam' => ScamCategory.charity,
      _ => null,
    };
  }

  /// "GenerateSafetyRecommendation".
  String get safetyRecommendation => switch (classification) {
        Classification.scamDetected =>
          'Do not reply, click suspicious links, share personal information '
              'or send money. Verify through official channels.',
        Classification.suspicious =>
          'Verify sender identity through official websites, apps or '
              'customer support.',
        Classification.lowRisk => referenceVerified
            ? 'The sender matches a verified reference. Continue to verify '
                'important instructions independently.'
            : 'No major scam indicators were detected. However, this does '
                'not guarantee safety.',
      };

  List<DetectionReason> get warnings =>
      reasons.where((r) => r.isWarning).toList();

  List<DetectionReason> get reassurances =>
      reasons.where((r) => !r.isWarning).toList();

  /// Up to [limit] distinct trigger words, e.g. "bank, OTP, reward".
  List<String> keywords({int limit = 5}) {
    final seen = <String>{};
    final result = <String>[];
    for (final reason in warnings) {
      for (final m in reason.matches) {
        if (!seen.add(m.toLowerCase())) continue;
        result.add(m);
        if (result.length == limit) return result;
      }
    }
    return result;
  }
}
