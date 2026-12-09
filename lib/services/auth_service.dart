import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserAccount {
  const UserAccount({
    required this.name,
    required this.email,
    this.studentId,
    required this.salt,
    required this.passwordHash,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        name: json['name'] as String,
        email: json['email'] as String,
        studentId: json['studentId'] as String?,
        salt: json['salt'] as String,
        passwordHash: json['hash'] as String,
      );

  final String name;
  final String email;
  final String? studentId;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'studentId': studentId,
        'salt': salt,
        'hash': passwordHash,
      };
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Accounts stored only on this device, with salted and hashed passwords.
///
/// Swap this for Firebase Authentication when accounts need to work across
/// devices (see README).
class LocalAuthService {
  LocalAuthService(this._prefs);

  static const _accountsKey = 'accounts';
  static const _hashRounds = 5000;

  final SharedPreferences _prefs;

  Map<String, UserAccount> _accounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        UserAccount.fromJson(Map<String, dynamic>.from(value as Map)),
      ),
    );
  }

  Future<void> _save(Map<String, UserAccount> accounts) => _prefs.setString(
        _accountsKey,
        jsonEncode(accounts.map((k, v) => MapEntry(k, v.toJson()))),
      );

  UserAccount? findByEmail(String email) =>
      _accounts()[email.trim().toLowerCase()];

  Future<UserAccount> register({
    required String name,
    required String email,
    String? studentId,
    required String password,
  }) async {
    final accounts = _accounts();
    final key = email.trim().toLowerCase();
    final id = studentId?.trim() ?? '';
    if (accounts.containsKey(key)) {
      throw const AuthException(
          'An account with this email already exists on this device.');
    }
    if (id.isNotEmpty &&
        accounts.values.any((a) => a.studentId?.toLowerCase() == id.toLowerCase())) {
      throw const AuthException('This student ID is already registered.');
    }
    final salt = _randomSalt();
    final account = UserAccount(
      name: name.trim(),
      email: key,
      studentId: id.isEmpty ? null : id,
      salt: salt,
      passwordHash: _hash(password, salt),
    );
    accounts[key] = account;
    await _save(accounts);
    return account;
  }

  /// [identifier] is an email address or student ID.
  UserAccount login(String identifier, String password) {
    final id = identifier.trim().toLowerCase();
    final accounts = _accounts();
    var account = accounts[id];
    if (account == null) {
      for (final a in accounts.values) {
        if (a.studentId?.toLowerCase() == id) account = a;
      }
    }
    if (account == null || _hash(password, account.salt) != account.passwordHash) {
      throw const AuthException('Incorrect email/student ID or password.');
    }
    return account;
  }

  static String _randomSalt() {
    final random = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static String _hash(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(salt));
    var digest = hmac.convert(utf8.encode(password)).bytes;
    for (var i = 0; i < _hashRounds; i++) {
      digest = hmac.convert(digest).bytes;
    }
    return base64Encode(digest);
  }
}
