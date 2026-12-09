/// "REPORT_STATUSES" from the detection pseudocode. Verified and Rejected are
/// set by the future admin review module.
enum ReportStatus {
  userReported('User Reported'),
  manualVerification('Manual Verification'),
  verified('Verified Report'),
  rejected('Rejected Report');

  const ReportStatus(this.label);

  final String label;

  /// Counted in the sender's accepted report count.
  bool get isAccepted => this == userReported || this == verified;

  static ReportStatus fromName(String? name) =>
      values.asNameMap()[name] ?? userReported;
}

/// Reasons a user can pick when reporting ("REPORT_REASON_OPTIONS").
class ReportReasons {
  static const suspiciousLink = 'Suspicious link';
  static const askedForOtp = 'Asked for OTP or password';
  static const requestedPayment = 'Requested payment';
  static const impersonated = 'Impersonated organisation';
  static const fakePrizeOrJob = 'Fake prize or job offer';
  static const suspiciousCall = 'Suspicious phone call or message';
  static const unusualSender = 'Unusual sender or phone number';
  static const urgentOrThreatening = 'Urgent or threatening message';
  static const other = 'Other';

  static const all = [
    suspiciousLink,
    askedForOtp,
    requestedPayment,
    impersonated,
    fakePrizeOrJob,
    suspiciousCall,
    unusualSender,
    urgentOrThreatening,
    other,
  ];
}

/// Options for the report form's scam category selector.
class ScamCategories {
  static const all = [
    'OTP Scam',
    'Investment Scam',
    'Parcel Delivery Scam',
    'Job Offer Scam',
    'Prize or Reward Scam',
    'Impersonation Scam',
    'Charity Scam',
    'Family Impersonation Scam',
    'Malicious App Scam',
    'Phone Call Scam',
    'Other',
  ];

  /// The category to pre-select for a detected message type, if any.
  static String? forDetectedType(String type) =>
      all.contains(type) ? type : null;
}

/// "ScamReport RECORD".
class ScamReport {
  const ScamReport({
    required this.id,
    required this.reporterId,
    required this.sender,
    required this.message,
    required this.scamCategory,
    required this.reasons,
    required this.classification,
    required this.totalRisk,
    required this.senderTrust,
    required this.status,
    required this.createdAt,
  });

  factory ScamReport.fromJson(Map<String, dynamic> json) => ScamReport(
        id: json['id'] as String,
        reporterId: json['reporter'] as String? ?? 'guest',
        sender: json['sender'] as String,
        message: json['message'] as String,
        scamCategory:
            json['category'] as String? ?? json['type'] as String? ?? 'Other',
        reasons: [for (final r in json['reasons'] as List) r as String],
        classification: json['classification'] as String? ?? '',
        totalRisk: json['risk'] as int? ?? 0,
        senderTrust: json['trust'] as String? ?? '',
        status: ReportStatus.fromName(json['status'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  final String id;

  /// The account (or guest) that submitted the report, used to stop
  /// duplicate reports.
  final String reporterId;

  /// Normalised sender or phone number.
  final String sender;
  final String message;
  final String scamCategory;
  final List<String> reasons;

  /// Scan result when the report was submitted.
  final String classification;
  final int totalRisk;
  final String senderTrust;

  final ReportStatus status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'reporter': reporterId,
        'sender': sender,
        'message': message,
        'category': scamCategory,
        'reasons': reasons,
        'classification': classification,
        'risk': totalRisk,
        'trust': senderTrust,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };
}
