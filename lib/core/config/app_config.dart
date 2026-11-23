import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Build configuration read from `.env` (see `.env.example`).
///
/// There is no compiled-in URL on purpose, as in the De9de9 app: a build that
/// talks to the wrong server should fail at boot, not silently.
final class AppConfig {
  const AppConfig({required this.baseUrl, required this.isDevMode});

  /// Scheme + host + port, without a trailing slash. Every endpoint is
  /// relative to it (see `ScannerApi`).
  final String baseUrl;

  /// `DEV_MODE=true`: logs on, DEV ribbon, `DEV_BASE_URL`.
  final bool isDevMode;

  /// Console logs: always in a debug build (so `flutter run` against the
  /// production server still explains what fails), and in a release build
  /// only with `DEV_MODE=true`.
  bool get logsEnabled => isDevMode || kDebugMode;

  static Future<AppConfig> load() async {
    await dotenv.load(fileName: '.env');

    final devMode =
        (dotenv.maybeGet('DEV_MODE') ?? '').trim().toLowerCase() == 'true';
    final key = devMode ? 'DEV_BASE_URL' : 'BASE_URL';
    final url = (dotenv.maybeGet(key) ?? '').trim();
    if (url.isEmpty) {
      throw StateError('$key is missing from .env (copy .env.example).');
    }
    return AppConfig(
      baseUrl: url.replaceFirst(RegExp(r'/+$'), ''),
      isDevMode: devMode,
    );
  }
}
