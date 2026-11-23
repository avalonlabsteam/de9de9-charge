import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/error/result.dart';

/// Runs a data-source call and answers a [Result]: the one place repositories
/// turn thrown errors into failures. The mapper logs each one (request, server
/// answer, decision), tagged with [operation].
Future<Result<T>> guard<T>(String operation, Future<T> Function() body) async {
  try {
    return Success(await body());
  } catch (error, stackTrace) {
    return Failure(
      FailureMapper.fromError(
        error,
        stackTrace: stackTrace,
        operation: operation,
      ),
    );
  }
}
