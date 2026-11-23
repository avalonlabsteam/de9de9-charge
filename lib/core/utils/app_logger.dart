import 'dart:io';

import 'package:logger/logger.dart';

/// Console logging, switched by `AppConfig.logsEnabled` at boot: on in debug
/// builds, off in release builds unless `DEV_MODE=true`.
abstract final class AppLogger {
  /// Off under `flutter test`, so test output stays readable.
  static bool enabled = !Platform.environment.containsKey('FLUTTER_TEST');

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 6,
      lineLength: 120,
    ),
  );

  static void d(String message) {
    if (enabled) _logger.d(message);
  }

  static void i(String message) {
    if (enabled) _logger.i(message);
  }

  static void w(String message) {
    if (enabled) _logger.w(message);
  }

  static void e(String message, {Object? error, StackTrace? stackTrace}) {
    if (enabled) _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
