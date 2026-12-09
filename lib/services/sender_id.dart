import '../data/sender_directory.dart';

/// Sender trust levels ("TRUST_LEVELS" in the detection pseudocode).
enum SenderTrust {
  officialBank('Official Bank'),
  officialTelco('Official Telco'),
  governmentGateway('Government Gateway'),
  officialVerified('Official Verified'),
  referencePending('Reference Match Pending Verification'),
  unknown('Unknown'),
  untrusted('Untrusted'),
  notProvided('Not Provided');

  const SenderTrust(this.label);

  final String label;

  /// Matches a verified reference ("reference_verified").
  bool get isOfficial =>
      this == officialBank ||
      this == officialTelco ||
      this == governmentGateway ||
      this == officialVerified;

  /// Senders that get the baseline score and the behaviour rules.
  bool get isUnverifiedSender =>
      this == unknown || this == untrusted || this == notProvided;
}

/// How the message was received. The Malaysian anti-smishing rules apply to
/// SMS only.
enum MessageChannel {
  sms('SMS'),
  whatsapp('WhatsApp'),
  other('Other');

  const MessageChannel(this.label);

  final String label;

  static MessageChannel fromName(String? name) =>
      values.asNameMap()[name] ?? sms;
}

/// References in the sender database that match one sender.
class SenderMatch {
  const SenderMatch([this.references = const []]);

  final List<SenderReference> references;

  bool get isEmpty => references.isEmpty;

  Set<String> get organisations => {
        for (final r in references)
          if (r.organisation.isNotEmpty) r.organisation,
      };

  /// "sender matches more than one organisation".
  bool get isAmbiguous => organisations.length > 1;

  bool get isReportingContact =>
      references.any((r) => r.category == SenderCategory.reportingContact);

  /// The verified reference, if there is exactly one organisation and its
  /// record is verified. Reporting contacts are never authenticated senders.
  SenderReference? get verifiedReference {
    if (isAmbiguous) return null;
    for (final r in references) {
      if (r.verified && r.category != SenderCategory.reportingContact) return r;
    }
    return null;
  }

  /// Trust level for a matched sender.
  SenderTrust get trust => switch (verifiedReference?.category) {
        SenderCategory.bank => SenderTrust.officialBank,
        SenderCategory.telco => SenderTrust.officialTelco,
        SenderCategory.government => SenderTrust.governmentGateway,
        SenderCategory.other => SenderTrust.officialVerified,
        _ => SenderTrust.referencePending,
      };

  /// "Maybank" or "Bank Islam / BSN / Shared gateway".
  String get organisationLabel => organisations.join(' / ');
}

/// Phone numbers, short codes and sender IDs such as `66628` or `MAXIS`.
class SenderId {
  /// "NormaliseSender": Malaysian phone numbers become `0123456789`, sender
  /// IDs become upper case without spaces (`80000 Maxis` becomes
  /// `80000MAXIS`), and international numbers keep their `+` prefix.
  static String normalize(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    final phone = normalizePhone(trimmed);
    if (phone != null) return phone;
    return trimmed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9&+]'), '');
  }

  /// Converts Malaysian numbers to local format (`+60 12-345 6789` becomes
  /// `0123456789`). International numbers keep their `+` prefix. Returns
  /// `null` if the input is not a valid phone number.
  static String? normalizePhone(String input) {
    var n = input.trim().replaceAll(RegExp(r'[\s\-().]'), '');
    if (n.startsWith('+60')) {
      n = '0${n.substring(3)}';
    } else if (n.startsWith('0060')) {
      n = '0${n.substring(4)}';
    } else if (n.startsWith('60') && (n.length == 11 || n.length == 12)) {
      n = '0${n.substring(2)}';
    } else if (n.startsWith('+')) {
      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(n) ? n : null;
    }
    final isMobile = RegExp(r'^01\d{8,9}$').hasMatch(n);
    final isLandline = RegExp(r'^0[3-9]\d{7,8}$').hasMatch(n);
    final isBusiness = RegExp(r'^1[38]00\d{6}$').hasMatch(n);
    return isMobile || isLandline || isBusiness ? n : null;
  }

  /// "matches normal Malaysian mobile format".
  static bool isNormalMobile(String normalized) =>
      RegExp(r'^01\d{8,9}$').hasMatch(normalized);

  static bool isInternational(String normalized) => normalized.startsWith('+');

  /// Formats a normalised mobile number as `+60 12-345 6789`.
  static String format(String normalized) {
    final n = normalized;
    if (!isNormalMobile(n)) return n;
    final prefix = n.substring(1, 3);
    final rest = n.substring(3);
    final split = rest.length == 7 ? 3 : 4;
    return '+60 $prefix-${rest.substring(0, split)} ${rest.substring(split)}';
  }

  /// Looks the normalised sender up in the sender reference database.
  static SenderMatch lookup(String normalized) {
    if (normalized.isEmpty) return const SenderMatch();
    return SenderMatch([
      for (final r in SenderDirectory.references)
        if (r.matches(normalized)) r,
    ]);
  }
}
