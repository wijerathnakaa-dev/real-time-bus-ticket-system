import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The on-phone "backend" storage. Everything the app knows (accounts, seats,
/// tickets, sales, alerts and the signed-in session) is saved as one JSON
/// document in the phone's app storage, so it survives closing the app.
/// No server or internet connection is needed.
class LocalStore {
  static const _key = 'citybus_go_db_v1';
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _p async => _prefs ??= await SharedPreferences.getInstance();

  Future<Map<String, dynamic>?> load() async {
    try {
      final raw = (await _p).getString(_key);
      if (raw == null || raw.isEmpty) return null;
      final data = jsonDecode(raw);
      return data is Map<String, dynamic> ? data : null;
    } catch (_) {
      return null; // damaged data: start again from the sample data
    }
  }

  Future<void> save(Map<String, dynamic> data) async {
    try {
      await (await _p).setString(_key, jsonEncode(data));
    } catch (_) {
      // Storage can fail in rare cases (for example a full disk); the app keeps working in memory.
    }
  }

  Future<void> clear() async {
    try {
      await (await _p).remove(_key);
    } catch (_) {}
  }
}

/// Password helpers: only a salted SHA-256 hash is stored, never the password.
class PasswordHasher {
  static final _rand = Random.secure();

  static String newSalt() => base64UrlEncode(List<int>.generate(16, (_) => _rand.nextInt(256)));

  static String hash(String password, String salt) => sha256.convert(utf8.encode('$salt:$password')).toString();

  static bool verify(String password, String salt, String hash) => PasswordHasher.hash(password, salt) == hash;
}

/// Keeps only digits and a leading +, so "+94 77 123 4567" and "0771234567" can be compared.
String normalizePhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('94')) return digits.substring(2);
  if (digits.startsWith('0')) return digits.substring(1);
  return digits;
}
