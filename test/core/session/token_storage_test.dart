import 'dart:convert';

import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/session/token_storage.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  const key = 'scanner.session.v1';
  const tokens = SessionTokens(
    accessToken: 'a',
    refreshToken: 'r',
    agentId: 'agent-1',
  );

  setUp(() => AppLogger.enabled = false);

  FakeSecureStorage storedWith({int failReads = 0}) =>
      FakeSecureStorage(failReads: failReads)
        ..values[key] = jsonEncode(tokens.toJson());

  test(
    'a read that fails for a moment is tried again: the session stays',
    () async {
      final secure = storedWith(failReads: 2);
      final storage = SecureTokenStorage(secure, Duration.zero);

      expect(await storage.read(), tokens);
      expect(secure.reads, 3);
      expect(secure.deleted, isEmpty);
    },
  );

  test(
    'a session that can never be read (restored from a backup) is wiped',
    () async {
      final secure = storedWith(failReads: 99);
      final storage = SecureTokenStorage(secure, Duration.zero);

      expect(await storage.read(), isNull);
      expect(secure.reads, 3);
      expect(secure.deleted, [key]);
    },
  );

  test('read once, then from memory', () async {
    final secure = storedWith();
    final storage = SecureTokenStorage(secure, Duration.zero);

    await storage.read();
    await storage.read();

    expect(secure.reads, 1);
  });
}
