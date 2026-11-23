import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  final receivedAt = DateTime.utc(2026, 11, 23, 9);

  test("the expiry is the arrival time plus the token's lifetime", () {
    // Issued (server clock) long before it arrived (phone clock).
    final token = fakeJwt('a', issuedAt: DateTime.utc(2026, 1, 1));

    expect(
      SessionTokens.localExpiryOf(token, receivedAt: receivedAt),
      DateTime.utc(2026, 11, 23, 10),
    );
  });

  test('a token that is not a JWT has no known expiry', () {
    expect(
      SessionTokens.localExpiryOf('opaque', receivedAt: receivedAt),
      isNull,
    );
    expect(
      SessionTokens.localExpiryOf('a.%%%.c', receivedAt: receivedAt),
      isNull,
    );
  });

  test('expiresWithin', () {
    final tokens = SessionTokens(
      accessToken: 'a',
      refreshToken: 'r',
      agentId: 'x',
      accessTokenExpiry: receivedAt,
    );
    const margin = Duration(minutes: 2);

    expect(
      tokens.expiresWithin(
        margin,
        now: receivedAt.subtract(const Duration(minutes: 3)),
      ),
      isFalse,
    );
    expect(
      tokens.expiresWithin(
        margin,
        now: receivedAt.subtract(const Duration(minutes: 1)),
      ),
      isTrue,
    );
    expect(
      tokens.expiresWithin(
        margin,
        now: receivedAt.add(const Duration(hours: 5)),
      ),
      isTrue,
    );
    expect(
      const SessionTokens(
        accessToken: 'a',
        refreshToken: 'r',
        agentId: 'x',
      ).expiresWithin(margin),
      isFalse,
      reason: 'unknown expiry: the 401 triggers the refresh',
    );
  });
}
