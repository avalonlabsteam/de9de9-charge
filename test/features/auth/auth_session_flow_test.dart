import 'dart:async';

import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:de9de9_scanner/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:de9de9_scanner/features/auth/data/models/login_response_model.dart';
import 'package:de9de9_scanner/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  const install = AppInstall(
    id: 'install-test-0001',
    platform: 'ios',
    version: '1.0.0+1',
  );

  setUp(() => AppLogger.enabled = false);

  group('sign-in', () {
    test(
      'says which install it is, and measures the token on the phone',
      () async {
        final token = fakeJwt('a', issuedAt: DateTime.utc(2026, 1, 1));
        final server = FakeAdapter(
          (_) => jsonBody(200, {
            'token': token,
            'refreshToken': 'r1',
            'accessTokenExpiry': '2026-01-01T01:00:00Z',
            'agent': {
              'id': 'agent-1',
              'code': 'COM-0001',
              'firstName': 'Ahmed',
              'lastName': 'Benali',
              'email': 'ahmed@de9de9.dz',
              'phoneNumber': null,
              'commissionRatePercent': 10,
            },
          }),
        );
        final dio = Dio(BaseOptions(baseUrl: 'https://scanner.test'))
          ..httpClientAdapter = server;

        final response = await AuthRemoteDataSourceImpl(
          dio,
          install,
        ).login(login: 'ahmed@de9de9.dz', password: 'password1');

        expect(server.requests.single.path, ScannerApi.login);
        expect(server.requests.single.data, {
          'login': 'ahmed@de9de9.dz',
          'password': 'password1',
          'installId': 'install-test-0001',
          'platform': 'ios',
          'appVersion': '1.0.0+1',
        });
        final left = response.tokens.accessTokenExpiry!.difference(
          DateTime.now().toUtc(),
        );
        expect(left.inMinutes, inInclusiveRange(58, 60));
      },
    );
  });

  group('sign-out', () {
    late InMemoryTokenStorage storage;
    late AuthSession session;
    late _FakeRemote remote;

    setUp(() async {
      storage = InMemoryTokenStorage();
      session = AuthSession(storage);
      await session.open(
        const SessionTokens(
          accessToken: 'a',
          refreshToken: 'r1',
          agentId: 'agent-1',
        ),
      );
      remote = _FakeRemote();
    });

    test('ends the session on the phone at once and on the server', () async {
      final repository = AuthRepositoryImpl(remote: remote, session: session);

      await repository.logout();

      expect(session.status, SessionStatus.unauthenticated);
      expect(storage.tokens, isNull);
      expect(session.takeNotice(), isNull);
      await pumpEventQueue();
      expect(remote.loggedOut, ['r1']);
    });

    test('no network: signed out on the phone anyway', () async {
      remote.fail = true;
      final repository = AuthRepositoryImpl(remote: remote, session: session);

      await repository.logout();
      await pumpEventQueue();

      expect(session.status, SessionStatus.unauthenticated);
      expect(storage.tokens, isNull);
      expect(remote.loggedOut, ['r1']);
    });

    test('the phone does not wait for the server', () async {
      remote.hold = Completer<void>();
      final repository = AuthRepositoryImpl(remote: remote, session: session);

      await repository.logout();

      expect(session.status, SessionStatus.unauthenticated);
      remote.hold!.complete();
    });
  });
}

class _FakeRemote implements AuthRemoteDataSource {
  final loggedOut = <String>[];
  bool fail = false;
  Completer<void>? hold;

  @override
  Future<LoginResponseModel> login({
    required String login,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> logout({required String refreshToken}) async {
    loggedOut.add(refreshToken);
    if (hold != null) await hold!.future;
    if (fail) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(path: ScannerApi.logout),
        reason: 'offline',
      );
    }
  }
}
