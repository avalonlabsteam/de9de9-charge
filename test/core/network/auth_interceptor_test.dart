import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/network/auth_interceptor.dart';
import 'package:de9de9_scanner/core/network/token_refresher.dart';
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
        'accessTokenExpiry': '2026-11-18T16:00:00Z',
      }),
    );
    final bare = Dio(BaseOptions(baseUrl: base))
      ..httpClientAdapter = refreshServer;

    api = Dio(BaseOptions(baseUrl: base));
    api.interceptors.add(
      AuthInterceptor(
        dio: api,
        session: session,
        refresher: TokenRefresher(dio: bare, session: session),
      ),
    );
  });

  void serve(ResponseBody Function(RequestOptions o) handler) {
    apiServer = FakeAdapter(handler);
    api.httpClientAdapter = apiServer;
  }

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
      'accessToken': 'old',
      'refreshToken': 'r1',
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
          refresher: TokenRefresher(dio: bare, session: session),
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
}
