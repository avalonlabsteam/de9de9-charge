import 'dart:async';

import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/network/api_log_interceptor.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late Dio dio;

  setUp(() {
    AppLogger.enabled = true;
    dio = Dio(BaseOptions(baseUrl: 'https://scanner.test'))
      ..interceptors.add(ApiLogInterceptor());
  });
  tearDown(() => AppLogger.enabled = false);

  /// What the call printed.
  Future<String> logOf(Future<void> Function() call) async {
    final printed = <String>[];
    await runZoned(
      () async {
        try {
          await call();
        } on DioException {
          // The error is logged; that is what is checked.
        }
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );
    return printed.join('\n');
  }

  test('logs the request and response bodies, credentials masked', () async {
    dio.httpClientAdapter = FakeAdapter(
      (_) => jsonBody(200, {
        'token': 'eyJ-secret-access',
        'refreshToken': 'secret-refresh',
        'agent': {'firstName': 'Ahmed', 'lastName': 'Benali'},
      }),
    );

    final log = await logOf(
      () => dio.post<dynamic>(
        ScannerApi.login,
        data: {'login': 'ahmed@de9de9.dz', 'password': 'p@ss-word'},
      ),
    );

    expect(log, contains('→ POST /api/v1/scanner/auth/login'));
    expect(log, contains('"login": "ahmed@de9de9.dz"'));
    expect(log, contains('← 200 POST /api/v1/scanner/auth/login'));
    expect(log, contains('"firstName": "Ahmed"'));
    expect(log, contains('"password": "***"'));
    expect(log, contains('"token": "***"'));
    expect(log, contains('"refreshToken": "***"'));
    for (final secret in ['p@ss-word', 'eyJ-secret-access', 'secret-refresh']) {
      expect(log, isNot(contains(secret)));
    }
  });

  test('logs the error body, and keeps the idempotency key visible', () async {
    dio.httpClientAdapter = FakeAdapter(
      (_) => jsonBody(409, {
        'success': false,
        'code': 'LIMIT_DAILY',
        'message': 'Limite atteinte',
      }),
    );

    final log = await logOf(
      () => dio.post<dynamic>(
        ScannerApi.visitSales('v-1'),
        data: {'kind': 1, 'coinPackId': 'p', 'idempotencyKey': 'k-123'},
      ),
    );

    expect(log, contains('"idempotencyKey": "k-123"'));
    expect(log, contains('✕ 409 POST /api/v1/scanner/visits/v-1/sales'));
    expect(log, contains('"code": "LIMIT_DAILY"'));
  });

  test('shows the query of a GET', () async {
    dio.httpClientAdapter = FakeAdapter((_) => jsonBody(200, {'items': []}));

    final log = await logOf(
      () => dio.get<dynamic>(
        ScannerApi.mySales,
        queryParameters: {'page': 2, 'pageSize': 20},
      ),
    );

    expect(log, contains('→ GET /api/v1/scanner/me/sales?page=2&pageSize=20'));
  });
}
