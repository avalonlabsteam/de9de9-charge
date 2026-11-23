import 'dart:async';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/network/auth_interceptor.dart';
import 'package:de9de9_scanner/core/network/token_refresher.dart';
import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  const base = 'https://scanner.test';
  const tokens = SessionTokens(
    accessToken: 'old',
    refreshToken: 'r1',
    agentId: 'agent-1',
  );
  const install = AppInstall(
    id: 'install-test-0001',
    platform: 'android',
    version: '1.0.0+1',
  );

  late InMemoryTokenStorage storage;
  late AuthSession session;
  late FakeAdapter refreshServer;
  late FakeAdapter apiServer;
  late Dio api;

  setUp(() async {
    AppLogger.enabled = false;
    storage = InMemoryTokenStorage();
    session = AuthSession(storage);
    await session.open(tokens);

    refreshServer = FakeAdapter(
      (_) => jsonBody(200, {
        'token': 'new',
        'refreshToken': 'r2',
        'accessTokenExpiry': '2099-01-01T00:00:00Z',
      }),
    );
    final bare = Dio(BaseOptions(baseUrl: base))
      ..httpClientAdapter = refreshServer;

    api = Dio(BaseOptions(baseUrl: base));
    api.interceptors.add(
      AuthInterceptor(
        dio: api,
        session: session,
        refresher: TokenRefresher(
          dio: bare,
          session: session,
          install: install,
          retryDelays: const [Duration.zero, Duration.zero],
        ),
      ),
    );
  });

  void serve(ResponseBody Function(RequestOptions o) handler) {
    apiServer = FakeAdapter(handler);
    api.httpClientAdapter = apiServer;
  }

  /// Rebuilds the client with another refresh server.
  void refreshWith(FutureOr<ResponseBody> Function(RequestOptions o) handler) {
    refreshServer = FakeAdapter(handler);
    final bare = Dio(BaseOptions(baseUrl: base))
      ..httpClientAdapter = refreshServer;
    api.interceptors
      ..clear()
      ..add(
        AuthInterceptor(
          dio: api,
          session: session,
          refresher: TokenRefresher(
            dio: bare,
            session: session,
            install: install,
            retryDelays: const [Duration.zero, Duration.zero],
          ),
        ),
      );
  }

  Future<DioException?> failure(Future<Object?> call) =>
      call.then<DioException?>(
        (_) => null,
        onError: (Object e) => e as DioException,
      );

  Future<void> openExpiringIn(Duration left) => session.open(
    tokens.copyWith(accessTokenExpiry: DateTime.now().toUtc().add(left)),
  );

  String? bearer(RequestOptions o) => o.headers['Authorization'] as String?;

  test('signs requests with the stored access token', () async {
    serve((_) => jsonBody(200, {'ok': true}));

    await api.get<dynamic>(ScannerApi.me);

    expect(bearer(apiServer.requests.single), 'Bearer old');
    expect(
      apiServer.requests.single.headers.containsKey('X-App-Version'),
      isFalse,
    );
  });

  test('empty 401: refreshes once and replays the same body', () async {
    serve(
      (o) => bearer(o) == 'Bearer new'
          ? jsonBody(200, {'saleId': 's1'})
          : jsonBody(401),
    );
    final body = {'kind': 1, 'coinPackId': 'p', 'idempotencyKey': 'k-1'};

    final response = await api.post<dynamic>(
      ScannerApi.visitSales('v1'),
      data: body,
    );

    expect(response.statusCode, 200);
    expect(refreshServer.requests, hasLength(1));
    expect(refreshServer.requests.single.data, {
      'refreshToken': 'r1',
      'installId': 'install-test-0001',
      'platform': 'android',
      'appVersion': '1.0.0+1',
      'accessToken': 'old',
    });
    expect(apiServer.requests, hasLength(2));
    expect(apiServer.requests.last.data, body, reason: 'same idempotency key');
    expect(bearer(apiServer.requests.last), 'Bearer new');
    expect(storage.tokens?.accessToken, 'new');
    expect(storage.tokens?.refreshToken, 'r2');
    expect(session.isAuthenticated, isTrue);
  });

  test('requests that hit 401 together share one refresh', () async {
    serve((o) => bearer(o) == 'Bearer new' ? jsonBody(200, {}) : jsonBody(401));

    await Future.wait([
      api.get<dynamic>(ScannerApi.me),
      api.get<dynamic>(ScannerApi.todaySummary),
      api.get<dynamic>(ScannerApi.mySales),
    ]);

    expect(refreshServer.requests, hasLength(1));
  });

  test('refused refresh: signs out and fails as a session end', () async {
    serve((_) => jsonBody(401));
    refreshServer = FakeAdapter(
      (_) => jsonBody(401, {
        'success': false,
        'code': 'INVALID_CREDENTIALS',
        'message': 'Session invalide',
      }),
    );
    // Rebuild with the refusing refresh server.
    final bare = Dio(BaseOptions(baseUrl: base))
      ..httpClientAdapter = refreshServer;
    api.interceptors
      ..clear()
      ..add(
        AuthInterceptor(
          dio: api,
          session: session,
          refresher: TokenRefresher(
            dio: bare,
            session: session,
            install: install,
            retryDelays: const [Duration.zero, Duration.zero],
          ),
        ),
      );

    final error = await api
        .get<dynamic>(ScannerApi.me)
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    expect(error, isNotNull);
    expect(FailureMapper.fromError(error!).kind, FailureKind.sessionExpired);
    expect(session.status, SessionStatus.unauthenticated);
    expect(storage.tokens, isNull);
  });

  test('403 ACCOUNT_SUSPENDED: signs out with the server message', () async {
    serve(
      (_) => jsonBody(403, {
        'success': false,
        'code': 'ACCOUNT_SUSPENDED',
        'message': 'Compte suspendu par un administrateur',
      }),
    );

    final error = await api
        .get<dynamic>(ScannerApi.me)
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    expect(FailureMapper.fromError(error!).code, ApiErrorCode.accountSuspended);
    expect(session.status, SessionStatus.unauthenticated);
    expect(session.takeNotice(), 'Compte suspendu par un administrateur');
    expect(refreshServer.requests, isEmpty);
  });

  test('a business refusal leaves the session alone', () async {
    serve(
      (_) => jsonBody(409, {
        'success': false,
        'code': 'LIMIT_DAILY',
        'message': 'Limite journalière atteinte',
      }),
    );

    final error = await api
        .post<dynamic>(ScannerApi.visitSales('v1'), data: {})
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    final failure = FailureMapper.fromError(error!);
    expect(failure.code, ApiErrorCode.limitDaily);
    expect(failure.message, 'Limite journalière atteinte');
    expect(session.isAuthenticated, isTrue);
  });
  group('ahead of time', () {
    test('a token about to expire is refreshed before the call', () async {
      await openExpiringIn(const Duration(minutes: 1));
      serve(
        (o) => bearer(o) == 'Bearer new' ? jsonBody(200, {}) : jsonBody(401),
      );

      await api.get<dynamic>(ScannerApi.me);

      expect(refreshServer.requests, hasLength(1));
      expect(apiServer.requests, hasLength(1), reason: 'no 401 first');
      expect(bearer(apiServer.requests.single), 'Bearer new');
    });

    test('a token far from expiry is not refreshed', () async {
      await openExpiringIn(const Duration(minutes: 30));
      serve((_) => jsonBody(200, {}));

      await api.get<dynamic>(ScannerApi.me);

      expect(refreshServer.requests, isEmpty);
      expect(bearer(apiServer.requests.single), 'Bearer old');
    });

    test('no network for the early refresh: the call goes with the current '
        'token and the session stays', () async {
      await openExpiringIn(const Duration(minutes: 1));
      refreshWith((o) => throw offline(o));
      serve((_) => jsonBody(200, {}));

      await api.get<dynamic>(ScannerApi.me);

      expect(bearer(apiServer.requests.single), 'Bearer old');
      expect(refreshServer.requests, hasLength(3), reason: 'tried again twice');
      expect(session.isAuthenticated, isTrue);
      expect(storage.tokens?.refreshToken, 'r1');
    });

    test('the early refresh refused: signs out before the call', () async {
      await openExpiringIn(const Duration(minutes: 1));
      refreshWith(
        (_) => jsonBody(401, {
          'success': false,
          'code': 'SESSION_REVOKED',
          'message': 'Un administrateur a fermé votre session',
        }),
      );
      serve((_) => jsonBody(200, {}));

      final error = await failure(api.get<dynamic>(ScannerApi.me));

      expect(FailureMapper.fromError(error!).kind, FailureKind.sessionExpired);
      expect(apiServer.requests, isEmpty);
      expect(session.status, SessionStatus.unauthenticated);
      expect(session.takeNotice(), 'Un administrateur a fermé votre session');
    });

    test("a token's lifetime is measured on the phone: a wrong clock does not "
        'refresh every call', () async {
      // The token says it was issued on 2026-01-01 (server clock); only its
      // one-hour lifetime counts, from when it arrived.
      final fresh = fakeJwt('fresh');
      refreshWith(
        (_) => jsonBody(200, {
          'token': fresh,
          'refreshToken': 'r1',
          'accessTokenExpiry': '2026-01-01T01:00:00Z',
        }),
      );
      await openExpiringIn(const Duration(minutes: 1));
      serve((_) => jsonBody(200, {}));

      await api.get<dynamic>(ScannerApi.me);
      await api.get<dynamic>(ScannerApi.todaySummary);
      await api.get<dynamic>(ScannerApi.mySales);

      expect(refreshServer.requests, hasLength(1));
      final expiry = storage.tokens!.accessTokenExpiry!;
      expect(
        expiry.difference(DateTime.now().toUtc()).inMinutes,
        inInclusiveRange(58, 60),
      );
    });

    test('an older server handing the same token back: refreshed once, not '
        'before every call', () async {
      refreshWith(
        (_) => jsonBody(200, {
          'token': 'old',
          'refreshToken': 'r1',
          'accessTokenExpiry': null,
        }),
      );
      await openExpiringIn(const Duration(minutes: 1));
      serve((_) => jsonBody(200, {}));

      await api.get<dynamic>(ScannerApi.me);
      await api.get<dynamic>(ScannerApi.todaySummary);

      expect(refreshServer.requests, hasLength(1));
      expect(storage.tokens!.accessTokenExpiry, isNull);
    });
  });

  group("the server's word", () {
    for (final code in [
      'SESSION_INVALID',
      'SESSION_REVOKED',
      'SESSION_EXPIRED',
    ]) {
      test(
        '401 $code on a call: signs out with its message, no refresh',
        () async {
          serve(
            (_) => jsonBody(401, {
              'success': false,
              'code': code,
              'message': 'Message $code',
            }),
          );

          final error = await failure(api.get<dynamic>(ScannerApi.me));

          final mapped = FailureMapper.fromError(error!);
          expect(mapped.kind, FailureKind.sessionExpired);
          expect(mapped.message, 'Message $code');
          expect(refreshServer.requests, isEmpty);
          expect(session.status, SessionStatus.unauthenticated);
          expect(session.takeNotice(), 'Message $code');
          expect(storage.tokens, isNull);
        },
      );
    }

    test(
      'refresh refused with SESSION_EXPIRED: signs out with its message',
      () async {
        serve((_) => jsonBody(401));
        refreshWith(
          (_) => jsonBody(401, {
            'success': false,
            'code': 'SESSION_EXPIRED',
            'message': "Vous n'avez pas utilisé l'application depuis 30 jours",
          }),
        );

        final error = await failure(api.get<dynamic>(ScannerApi.me));

        expect(
          FailureMapper.fromError(error!).kind,
          FailureKind.sessionExpired,
        );
        expect(session.status, SessionStatus.unauthenticated);
        expect(
          session.takeNotice(),
          "Vous n'avez pas utilisé l'application depuis 30 jours",
        );
      },
    );

    test('refresh refused with 403 ACCOUNT_SUSPENDED: signs out', () async {
      serve((_) => jsonBody(401));
      refreshWith(
        (_) => jsonBody(403, {
          'success': false,
          'code': 'ACCOUNT_SUSPENDED',
          'message': 'Votre compte commercial est suspendu.',
        }),
      );

      await failure(api.get<dynamic>(ScannerApi.me));

      expect(session.status, SessionStatus.unauthenticated);
      expect(session.takeNotice(), 'Votre compte commercial est suspendu.');
    });
  });

  group('network failures never sign out', () {
    test('the refresh is tried again after a network failure', () async {
      var calls = 0;
      refreshWith(
        (o) => ++calls < 3
            ? throw offline(o)
            : jsonBody(200, {
                'token': 'new',
                'refreshToken': 'r1',
                'accessTokenExpiry': '2099-01-01T00:00:00Z',
              }),
      );
      serve(
        (o) => bearer(o) == 'Bearer new' ? jsonBody(200, {}) : jsonBody(401),
      );

      final response = await api.get<dynamic>(ScannerApi.me);

      expect(response.statusCode, 200);
      expect(refreshServer.requests, hasLength(3));
      expect(session.isAuthenticated, isTrue);
    });

    test('a 502 / 503 from the refresh is tried again', () async {
      var calls = 0;
      refreshWith((_) {
        calls++;
        if (calls == 1) return jsonBody(502);
        if (calls == 2) return jsonBody(503);
        return jsonBody(200, {
          'token': 'new',
          'refreshToken': 'r1',
          'accessTokenExpiry': '2099-01-01T00:00:00Z',
        });
      });
      serve(
        (o) => bearer(o) == 'Bearer new' ? jsonBody(200, {}) : jsonBody(401),
      );

      await api.get<dynamic>(ScannerApi.me);

      expect(refreshServer.requests, hasLength(3));
      expect(session.isAuthenticated, isTrue);
    });

    test(
      'still no network: the call fails, the agent stays signed in',
      () async {
        refreshWith((o) => throw offline(o));
        serve((_) => jsonBody(401));

        final error = await failure(api.get<dynamic>(ScannerApi.me));

        expect(FailureMapper.fromError(error!).kind, FailureKind.network);
        expect(refreshServer.requests, hasLength(3));
        expect(session.isAuthenticated, isTrue);
        expect(storage.tokens, tokens);
      },
    );

    test('a 401 without a code from the refresh (a proxy): the agent stays '
        'signed in', () async {
      refreshWith((_) => jsonBody(401));
      serve((_) => jsonBody(401));

      await failure(api.get<dynamic>(ScannerApi.me));

      expect(session.isAuthenticated, isTrue);
      expect(storage.tokens, tokens);
    });
  });
}
