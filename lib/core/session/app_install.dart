import 'dart:io';

import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

/// This install of the app, as the server knows it. The server keeps one
/// session per install, so an agent can be signed in on several phones at
/// once, and signing in again on this phone replaces only this phone's
/// session.
final class AppInstall {
  const AppInstall({required this.id, required this.platform, this.version});

  /// A random id made the first time the app runs, kept in secure storage:
  /// never copied to another phone by a backup (iOS keychain "this device
  /// only"; an Android keystore key can't be restored elsewhere), and kept by
  /// the iOS keychain across a reinstall on the same phone.
  final String id;

  /// `android` / `ios`, shown to the admin.
  final String platform;

  /// This build, `1.0.0+1` (version + build number), shown to the admin per
  /// phone. Null when the platform can't tell.
  final String? version;

  static const _key = 'scanner.install.v1';

  /// What the login and the refresh send (the refresh keeps the admin's view
  /// current after an update).
  Map<String, String> toJson() => {
    'installId': id,
    'platform': platform,
    'appVersion': ?version,
  };

  /// [version]: this build (see [buildVersion]); left out when null.
  static Future<AppInstall> load(
    FlutterSecureStorage storage, {
    String Function()? newId,
    String? platform,
    String? version,
  }) async {
    final os = platform ?? Platform.operatingSystem;
    String? stored;
    for (var attempt = 1; attempt <= 3 && stored == null; attempt++) {
      try {
        stored = await storage.read(key: _key);
        break;
      } on PlatformException catch (e) {
        AppLogger.w('[AppInstall] read failed (${e.code}), attempt $attempt');
        await Future<void>.delayed(Duration(milliseconds: 200 * attempt));
      }
    }
    if (stored != null && _valid(stored)) {
      return AppInstall(id: stored, platform: os, version: version);
    }

    final id = (newId ?? const Uuid().v4)();
    try {
      await storage.write(key: _key, value: id);
    } on PlatformException catch (e) {
      // Still usable for this run; the next run makes another (its sign-in
      // then opens a session of its own).
      AppLogger.w('[AppInstall] could not keep the install id: ${e.code}');
    }
    return AppInstall(id: id, platform: os, version: version);
  }

  /// `1.0.0+1` from the build (pubspec `version`), or null when it can't be
  /// read.
  static Future<String?> buildVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final version = info.version.trim();
      if (version.isEmpty) return null;
      final build = info.buildNumber.trim();
      return build.isEmpty ? version : '$version+$build';
    } on Object catch (e) {
      AppLogger.w('[AppInstall] no build version: ${e.runtimeType}');
      return null;
    }
  }

  /// What the server accepts: 8 to 64 letters, digits, `-` or `_`.
  static bool _valid(String id) =>
      RegExp(r'^[A-Za-z0-9_-]{8,64}$').hasMatch(id);

  @override
  String toString() => 'AppInstall($platform $version, $id)';
}
