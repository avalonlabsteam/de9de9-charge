import 'dart:async';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: '/api/v1/scanner/visits');

  DioException answer(int status, Object? data) => DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: request,
      statusCode: status,
      data: data,
    ),
  );

  test('reads the code and keeps the server French message', () {
    final failure = FailureMapper.fromError(
      answer(409, {
        'success': false,
        'code': 'VISIT_EXPIRED',
        'message': 'La visite a expiré, scannez de nouveau.',
      }),
    );

    expect(failure.kind, FailureKind.api);
    expect(failure.code, ApiErrorCode.visitExpired);
    expect(failure.code.requiresRescan, isTrue);
    expect(failure.message, 'La visite a expiré, scannez de nouveau.');
    expect(failure.isTransient, isFalse);
  });

  test('falls back to a French message when the server gave none', () {
    final failure = FailureMapper.fromError(
      answer(400, {'success': false, 'code': 'QR_INVALID'}),
    );

    expect(failure.code, ApiErrorCode.qrInvalid);
    expect(failure.message, AppStrings.errorQrInvalid);
  });

  test('an empty 401 is the end of the session', () {
    final failure = FailureMapper.fromError(answer(401, ''));

    expect(failure.kind, FailureKind.sessionExpired);
    expect(failure.endsSession, isTrue);
  });

  test('a 401 with INVALID_CREDENTIALS (login) is a refusal', () {
    final failure = FailureMapper.fromError(
      answer(401, {'success': false, 'code': 'INVALID_CREDENTIALS'}),
    );

    expect(failure.kind, FailureKind.api);
    expect(failure.code, ApiErrorCode.invalidCredentials);
  });

  test('a 5xx page is transient and never shown as is', () {
    final failure = FailureMapper.fromError(
      answer(502, '<html><body>Bad Gateway</body></html>'),
    );

    expect(failure.kind, FailureKind.server);
    expect(failure.isTransient, isTrue);
    expect(failure.message, AppStrings.errorServer);
  });

  test('transport failures are transient', () {
    final offline = FailureMapper.fromError(
      DioException(
        requestOptions: request,
        type: DioExceptionType.connectionError,
      ),
    );
    final slow = FailureMapper.fromError(
      DioException(
        requestOptions: request,
        type: DioExceptionType.receiveTimeout,
      ),
    );

    expect(offline.kind, FailureKind.network);
    expect(slow.kind, FailureKind.timeout);
    expect(offline.isTransient && slow.isTransient, isTrue);
  });

  test('a session ended by suspension keeps the reason and message', () {
    final failure = FailureMapper.fromError(
      DioException(
        requestOptions: request,
        error: const SessionEndedException(
          SignOutReason.suspended,
          message: 'Compte suspendu',
        ),
      ),
    );

    expect(failure.kind, FailureKind.sessionExpired);
    expect(failure.code, ApiErrorCode.accountSuspended);
    expect(failure.message, 'Compte suspendu');
  });

  test('logs the request and the decision (bodies are in the Dio log)', () {
    final printed = <String>[];
    AppLogger.enabled = true;
    addTearDown(() => AppLogger.enabled = false);

    runZoned(
      () => FailureMapper.fromError(
        DioException(
          requestOptions: RequestOptions(
            path: '/api/v1/scanner/visits/v-1/sales',
            method: 'POST',
          ),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: request,
            statusCode: 409,
            data: {
              'success': false,
              'code': 'LIMIT_DAILY',
              'message': 'Limite atteinte',
              'token': 'secret-token-value',
            },
          ),
        ),
        operation: 'submitSale',
      ),
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    final log = printed.join('\n');
    expect(
      log,
      contains(
        '[Failure][submitSale] POST /api/v1/scanner/visits/v-1/sales → 409',
      ),
    );
    expect(log, contains('→ api LIMIT_DAILY · transient: false'));
    expect(log, contains('shown: "Limite atteinte"'));
    expect(log, isNot(contains('secret-token-value')));
  });

  test('an unknown code keeps the server message', () {
    final failure = FailureMapper.fromError(
      answer(409, {'code': 'SOMETHING_NEW', 'message': 'Nouveau refus'}),
    );

    expect(failure.code, ApiErrorCode.unknown);
    expect(failure.message, 'Nouveau refus');
  });
}
