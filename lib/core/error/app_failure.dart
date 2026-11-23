import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:equatable/equatable.dart';

/// What kind of thing went wrong, independent of what the server said.
enum FailureKind {
  /// The server answered and refused (it carries an [ApiErrorCode]).
  api,

  /// The request never got an answer: no network.
  network,

  /// The request may have reached the server, but no answer came in time.
  timeout,

  /// The server answered with a 5xx.
  server,

  /// The session is over (refresh refused, suspended): the app signs out.
  sessionExpired,

  /// An answer that could not be read, or a bug.
  unexpected,
}

/// A failure the presentation layer can show and act on.
final class AppFailure extends Equatable {
  const AppFailure({
    required this.kind,
    required this.message,
    this.code = ApiErrorCode.unknown,
    this.statusCode,
  });

  final FailureKind kind;

  /// French, ready to show (the server's own words when it gave some).
  final String message;
  final ApiErrorCode code;
  final int? statusCode;

  /// The outcome on the server is unknown (it may or may not have applied the
  /// request). A sale in that state must be retried with the same key.
  bool get isTransient =>
      kind == FailureKind.network ||
      kind == FailureKind.timeout ||
      kind == FailureKind.server;

  /// The router already sent the agent to the login screen.
  bool get endsSession =>
      kind == FailureKind.sessionExpired ||
      code == ApiErrorCode.accountSuspended;

  @override
  List<Object?> get props => [kind, code, message, statusCode];

  @override
  String toString() => 'AppFailure($kind, ${code.wire}, $statusCode, $message)';
}
