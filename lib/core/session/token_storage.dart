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
  SecureTokenStorage([FlutterSecureStorage? storage, Duration? retryDelay])
    : _storage = storage ?? platformStorage,
      _retryDelay = retryDelay ?? const Duration(milliseconds: 300);

  /// The app's secure storage. On iOS, readable from the first unlock after
  /// a restart (the default, "while unlocked", fails when the app is woken
  /// with the screen locked), and never copied to another device by a backup.
  /// Items written with the old setting are still read, and rewritten with
  /// this one at the next write.
  static const platformStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final FlutterSecureStorage _storage;
  final Duration _retryDelay;

  /// Reads tried before the session is taken as unreadable for good.
  static const _readAttempts = 3;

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
      final raw = await _readRaw();
      _cache = raw == null
          ? null
          : SessionTokens.tryFromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      _cache = null;
    }
    _loaded = true;
    return _cache;
  }

  /// The keystore / keychain can fail for a moment (busy, just woken up): a
  /// failed read is tried again before the session is given up, so a passing
  /// glitch never signs the agent out.
  Future<String?> _readRaw() async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await _storage.read(key: _key);
      } on PlatformException catch (e) {
        if (attempt < _readAttempts) {
          AppLogger.w(
            '[TokenStorage] read failed (${e.code}), '
            'retry $attempt/${_readAttempts - 1}',
          );
          await Future<void>.delayed(_retryDelay * attempt);
          continue;
        }
        // Still unreadable: sealed with a key this device no longer has
        // (restored from a backup). It can never be read, so the agent signs
        // in again.
        AppLogger.w('[TokenStorage] unreadable session, wiping: ${e.code}');
        try {
          await _storage.delete(key: _key);
        } on PlatformException catch (e) {
          AppLogger.w('[TokenStorage] could not delete the session: ${e.code}');
        }
        return null;
      }
    }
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
