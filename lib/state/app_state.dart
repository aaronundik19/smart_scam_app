import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/awareness_progress.dart';
import '../models/quiz_question.dart';
import '../models/scam_category.dart';
import '../models/scam_report.dart';
import '../services/auth_service.dart';
import '../services/phone_checker.dart';
import '../services/report_database.dart';
import '../services/report_rules.dart';
import '../services/scam_detector.dart';
import '../services/sender_id.dart';

/// App-wide state: the signed-in user (or guest), their awareness progress
/// and the scam reports made on this device. Everything is saved on the
/// device only.
class AppState extends ChangeNotifier {
  AppState(this._prefs) : auth = LocalAuthService(_prefs) {
    _restore();
  }

  static Future<AppState> load() async =>
      AppState(await SharedPreferences.getInstance());

  static const _sessionKey = 'session';
  static const _reportsKey = 'scam_reports';

  final SharedPreferences _prefs;
  final LocalAuthService auth;

  UserAccount? _user;
  bool _guest = false;
  AwarenessProgress _progress = const AwarenessProgress();
  List<ScamReport> _reports = [];

  bool get hasSession => _user != null || _guest;
  bool get isGuest => _guest;
  UserAccount? get user => _user;
  String get displayName => _user?.name ?? 'Guest';
  String get firstName => displayName.split(' ').first;
  AwarenessProgress get progress => _progress;
  int get awarenessScore => _progress.awarenessScore;

  /// Identifies who submitted a report, to stop duplicate reports.
  String get reporterId => _user != null ? 'user:${_user!.email}' : 'guest';

  /// Reports submitted by the current user, newest first ("ViewReportHistory").
  List<ScamReport> get reports => List.unmodifiable([
        for (final r in _reports.reversed)
          if (r.reporterId == reporterId) r,
      ]);

  ReportDatabase get reportDatabase => ReportDatabase(reports: _reports);
  ScamDetector get detector => ScamDetector(database: reportDatabase);
  PhoneChecker get phoneChecker => PhoneChecker(database: reportDatabase);

  String get _progressKey =>
      _user != null ? 'progress:user:${_user!.email}' : 'progress:guest';

  void _restore() {
    _reports = _loadReports();
    final session = _prefs.getString(_sessionKey);
    if (session == 'guest') {
      _guest = true;
    } else if (session != null && session.startsWith('user:')) {
      _user = auth.findByEmail(session.substring(5));
    }
    if (hasSession) _progress = _loadProgress();
  }

  List<ScamReport> _loadReports() {
    final raw = _prefs.getString(_reportsKey);
    if (raw == null) return [];
    try {
      return [
        for (final r in jsonDecode(raw) as List)
          ScamReport.fromJson(Map<String, dynamic>.from(r as Map)),
      ];
    } on Object {
      return [];
    }
  }

  AwarenessProgress _loadProgress() {
    final raw = _prefs.getString(_progressKey);
    if (raw == null) return const AwarenessProgress();
    try {
      return AwarenessProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return const AwarenessProgress();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    String? studentId,
    required String password,
  }) async {
    final account = await auth.register(
      name: name,
      email: email,
      studentId: studentId,
      password: password,
    );
    await _startUserSession(account);
  }

  Future<void> login(String identifier, String password) =>
      _startUserSession(auth.login(identifier, password));

  Future<void> _startUserSession(UserAccount account) async {
    _user = account;
    _guest = false;
    await _prefs.setString(_sessionKey, 'user:${account.email}');
    _progress = _loadProgress();
    notifyListeners();
  }

  Future<void> continueAsGuest() async {
    _user = null;
    _guest = true;
    await _prefs.setString(_sessionKey, 'guest');
    _progress = _loadProgress();
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    _guest = false;
    _progress = const AwarenessProgress();
    await _prefs.remove(_sessionKey);
    notifyListeners();
  }

  void recordScan() => _setProgress(_progress.copyWith(scans: _progress.scans + 1));

  void recordLessonViewed(ScamCategory category) {
    if (_progress.lessonsViewed.contains(category.name)) return;
    _setProgress(_progress.copyWith(
      lessonsViewed: {..._progress.lessonsViewed, category.name},
    ));
  }

  void recordAnswer(QuizQuestion question, {required bool correct}) {
    _setProgress(_progress.copyWith(answers: [
      ..._progress.answers,
      QuizAnswer(
        questionId: question.id,
        correct: correct,
        answeredAt: DateTime.now(),
      ),
    ]));
  }

  /// "SaveQuizProgress": stores a completed quiz.
  void recordQuizAttempt({required int correct, required int total}) {
    _setProgress(_progress.copyWith(quizAttempts: [
      ..._progress.quizAttempts,
      QuizAttempt(correct: correct, total: total, takenAt: DateTime.now()),
    ]));
  }

  /// Clears this user's progress, e.g. between participants in user testing.
  void resetProgress() => _setProgress(const AwarenessProgress());

  /// "SubmitReport". Call [ReportRules.validate] first. A second report for
  /// the same sender by the same user is not stored; the existing report is
  /// returned instead.
  Future<ReportSubmission> submitReport({
    required String sender,
    required String message,
    required String category,
    required List<String> reasons,
    MessageChannel channel = MessageChannel.sms,
  }) async {
    final senderId = SenderId.normalize(sender);
    final existing = reportDatabase.existingReport(reporterId, senderId);
    if (existing != null) {
      return ReportSubmission(existing, duplicate: true);
    }
    final result = detector.analyse(message, sender: sender, channel: channel);
    final report = ScamReport(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      reporterId: reporterId,
      sender: senderId,
      message: message.trim(),
      scamCategory: category,
      reasons: List.unmodifiable(reasons),
      classification: result.classification.label,
      totalRisk: result.totalRisk,
      senderTrust: result.senderTrust.label,
      status: ReportRules.statusFor(
        result,
        unclear: ReportRules.isUnclear(message, reasons),
      ),
      createdAt: DateTime.now(),
    );
    _reports = [..._reports, report];
    await _saveReports();
    notifyListeners();
    return ReportSubmission(report, duplicate: false);
  }

  /// Clears the current user's report history.
  Future<void> clearReportHistory() async {
    _reports = [
      for (final r in _reports)
        if (r.reporterId != reporterId) r,
    ];
    await _saveReports();
    notifyListeners();
  }

  Future<void> _saveReports() => _prefs.setString(
        _reportsKey,
        jsonEncode([for (final r in _reports) r.toJson()]),
      );

  void _setProgress(AwarenessProgress progress) {
    _progress = progress;
    _prefs.setString(_progressKey, jsonEncode(progress.toJson()));
    notifyListeners();
  }
}

/// Result of [AppState.submitReport].
class ReportSubmission {
  const ReportSubmission(this.report, {required this.duplicate});

  final ScamReport report;

  /// The user had already reported this sender; [report] is that report.
  final bool duplicate;
}

/// Makes [AppState] available to the widget tree.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  /// Returns the state and rebuilds [context] when it changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;

  /// Returns the state without listening, for use in callbacks.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}
