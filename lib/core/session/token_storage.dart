import 'dart:convert';

import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the session's tokens live between launches.
abstract interface class TokenStorage {
  Future<SessionTokens?> read();
  Future<void> write(SessionTokens tokens);
  Future<void> clear();
}

/// Keychain / Keystore storage, held in memory once read: the interceptor
/// reads the token on every request and the keystore is slow.
final class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  final FlutterSecureStorage _storage;

  static const _key = 'scanner.session.v1';
  static const _installedFlag = 'scanner.installed';

  SessionTokens? _cache;
  bool _loaded = false;

  /// The iOS keychain survives an uninstall: a fresh install must not inherit
  /// the previous install's session (the phone may have changed hands).
  Future<void> wipeIfFreshInstall(SharedPreferences prefs) async {
    if (prefs.getBool(_installedFlag) == true) return;
    await clear();
    await prefs.setBool(_installedFlag, true);
  }

  @override
  Future<SessionTokens?> read() async {
    if (_loaded) return _cache;
    try {
      final raw = await _storage.read(key: _key);
      _cache = raw == null
          ? null
          : SessionTokens.tryFromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on PlatformException catch (e) {
      // Sealed with a key this device no longer has (restore from backup):
      // it can never be read, so the agent signs in again.
      AppLogger.w('[TokenStorage] unreadable session, wiping: ${e.code}');
      await _storage.delete(key: _key);
      _cache = null;
    } on FormatException {
      _cache = null;
    }
    _loaded = true;
    return _cache;
  }

  @override
  Future<void> write(SessionTokens tokens) async {
    _cache = tokens;
    _loaded = true;
    await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
  }

  @override
  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    try {
      await _storage.delete(key: _key);
    } on PlatformException catch (e) {
      AppLogger.w('[TokenStorage] could not delete the session: ${e.code}');
    }
  }
}
