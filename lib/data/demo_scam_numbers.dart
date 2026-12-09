/// A number reported as used in scams.
class ScamNumberRecord {
  const ScamNumberRecord(this.number, this.reports, this.scamType);

  /// Normalised local format, e.g. `0123456789`.
  final String number;
  final int reports;
  final String scamType;
}

/// Demo database for the Phone Number Checker ("Results based on demo
/// database" on the prototype).
///
/// These are made-up numbers for demonstrations and testing only. Before real
/// use, replace them with numbers from a verified source, e.g. moderated user
/// reports stored in Firebase.
const demoScamNumbers = <ScamNumberRecord>[
  ScamNumberRecord('0123456789', 14, 'Bank impersonation (asks for OTP)'),
  ScamNumberRecord('0198765432', 9, 'Fake police / parcel call (Macau scam)'),
  ScamNumberRecord('01112345678', 7, 'Part-time job scam (Telegram)'),
  ScamNumberRecord('0172223333', 5, 'Lucky draw prize scam'),
  ScamNumberRecord('0387654321', 4, 'Fake LHDN tax arrears call'),
];
