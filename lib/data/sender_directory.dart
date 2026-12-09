/// "MALAYSIAN SENDER REFERENCE DATABASE" from the detection pseudocode.
///
/// Every record has a verification status. Only records checked against an
/// authoritative source are "Verified Reference"; everything else is
/// "Pending Verification" and is never treated as an official sender. To mark
/// a record as verified, set `verified: true` and fill in `source` and
/// `lastVerified`.
enum SenderCategory {
  bank('Bank'),
  telco('Telco'),
  government('Government'),
  reportingContact('Reporting contact'),
  other('Other');

  const SenderCategory(this.label);

  final String label;
}

/// How the organisation uses the identifier ("permitted_channel").
enum ReferenceChannel {
  sms('SMS'),
  voice('Voice calls');

  const ReferenceChannel(this.label);

  final String label;
}

class SenderReference {
  const SenderReference(
    this.identifier,
    this.organisation,
    this.category,
    this.channel, {
    this.pattern,
    this.verified = false,
    this.source,
    this.lastVerified,
  });

  /// Normalised sender (e.g. `66628`), or a readable pattern such as
  /// `80XXX MAXIS` when [pattern] is set.
  final String identifier;

  /// Empty when the organisation is not known (earlier prototype records).
  final String organisation;
  final SenderCategory category;
  final ReferenceChannel channel;

  /// Regular expression matched against the normalised sender.
  final String? pattern;
  final bool verified;
  final String? source;
  final String? lastVerified;

  String get verificationStatus =>
      verified ? 'Verified Reference' : 'Pending Verification';

  bool matches(String normalized) {
    final pattern = this.pattern;
    if (pattern == null) return identifier == normalized;
    return (_patterns[pattern] ??= RegExp(pattern)).hasMatch(normalized);
  }

  static final _patterns = <String, RegExp>{};
}

class SenderDirectory {
  static const references = <SenderReference>[
    // Bank SMS short codes (pending verification).
    SenderReference('66628', 'Maybank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('62886', 'CIMB Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('62666', 'CIMB Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('68333', 'Public Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('63232', 'Public Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('66223', 'RHB Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('62178', 'AmBank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('66600', 'Hong Leong Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('63222', 'Alliance Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('66300', 'Bank Islam', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('66300', 'BSN', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('63633', 'UOB Bank', SenderCategory.bank, ReferenceChannel.sms),
    SenderReference('62333', 'Affin Bank', SenderCategory.bank, ReferenceChannel.sms),

    // Bank contact numbers (pending verification).
    SenderReference('0358914744', 'Maybank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('1300886688', 'Maybank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0362047788', 'CIMB Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0321768000', 'Public Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0392068118', 'RHB Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0321788888', 'AmBank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0376268899', 'Hong Leong Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0355169988', 'Alliance Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0326900900', 'Bank Islam', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('1300881900', 'BSN', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0326128100', 'UOB Bank', SenderCategory.bank, ReferenceChannel.voice),
    SenderReference('0382302222', 'Affin Bank', SenderCategory.bank, ReferenceChannel.voice),

    // Telco SMS short codes and sender IDs.
    SenderReference('29000MYCD', 'CelcomDigi', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('22228MYCD', 'CelcomDigi', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('20000', 'Celcom', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('28882', 'Celcom', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('78227MYCD', 'Celcom', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('2000', 'Digi', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('2691', 'Digi', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('2901', 'Digi', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference('28882', 'U Mobile', SenderCategory.telco, ReferenceChannel.sms),
    SenderReference(
      '80XXX MAXIS',
      'Maxis',
      SenderCategory.telco,
      ReferenceChannel.sms,
      pattern: r'^80\d{3}MAXIS$',
      verified: true,
      source: 'Maxis official SMS sender format "80XXX MAXIS" '
          '(add the link and date you checked)',
    ),
    SenderReference(
      '80XXX HLINK',
      'Hotlink',
      SenderCategory.telco,
      ReferenceChannel.sms,
      pattern: r'^80\d{3}HLINK$',
      verified: true,
      source: 'Maxis official SMS sender format "80XXX HLINK" '
          '(add the link and date you checked)',
    ),
    SenderReference('UMOBILE', 'U Mobile', SenderCategory.telco, ReferenceChannel.sms),

    // Shared gateway and reporting contacts. 997 is the NSRC phone hotline
    // and must not be treated as an authenticated SMS sender.
    SenderReference('66300', 'Shared gateway', SenderCategory.government, ReferenceChannel.sms),
    SenderReference('15888', 'Reporting contact', SenderCategory.reportingContact, ReferenceChannel.voice),
    SenderReference('997', 'National Scam Response Centre (NSRC)', SenderCategory.reportingContact, ReferenceChannel.voice),

    // Senders from the previous prototype (organisation not recorded).
    SenderReference('100', '', SenderCategory.other, ReferenceChannel.sms),
    SenderReference('2691', '', SenderCategory.other, ReferenceChannel.sms),
    SenderReference('2901', '', SenderCategory.other, ReferenceChannel.sms),
    SenderReference('22228MYCD', '', SenderCategory.other, ReferenceChannel.sms),
    SenderReference('69970', '', SenderCategory.other, ReferenceChannel.sms),
    SenderReference('1300885465', '', SenderCategory.other, ReferenceChannel.voice),
    SenderReference('0162211800', '', SenderCategory.other, ReferenceChannel.voice),
  ];
}

/// Names used to decide whether a message claims to come from an
/// organisation ("message claims organisational authority").
class OrganisationKeywords {
  static const bank = [
    'bank', 'banking', 'maybank', 'maybank2u', 'cimb', 'public bank', 'rhb',
    'hong leong', 'ambank', 'bank islam', 'bsn', 'bank rakyat', 'affin',
    'alliance bank', 'agrobank', 'uob', 'ocbc', 'hsbc', 'bank negara', 'bnm',
    'e-wallet', 'ewallet', 'tng', "touch 'n go", 'touch n go', 'grabpay',
    'shopeepay', 'duitnow',
  ];

  static const telco = [
    'maxis', 'hotlink', 'celcom', 'digi', 'celcomdigi', 'umobile', 'u mobile',
    'unifi', 'telekom',
  ];

  static const government = [
    'lhdn', 'pdrm', 'police', 'polis', 'kastam', 'customs', 'jpj',
    'government', 'kerajaan', 'mahkamah', 'court', 'bank negara', 'bnm', 'kwsp',
    'epf', 'perkeso', 'socso', 'sprm', 'macc',
  ];

  static const courier = [
    'courier', 'kurier', 'pos malaysia', 'poslaju', 'pos laju', 'gd express',
    'gdex', 'j&t', 'ninja van', 'dhl', 'fedex', 'shopee express', 'city-link',
  ];

  static const all = [...bank, ...telco, ...government, ...courier];
}
