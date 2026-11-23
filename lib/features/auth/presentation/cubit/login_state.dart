import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:equatable/equatable.dart';

enum LoginStatus { idle, submitting, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.idle,
    this.failure,
    this.obscurePassword = true,
    this.notice,
  });

  final LoginStatus status;
  final AppFailure? failure;
  final bool obscurePassword;

  /// Why the agent was signed out (suspended, session expired), if they were.
  final String? notice;

  bool get isSubmitting => status == LoginStatus.submitting;

  LoginState copyWith({
    LoginStatus? status,
    AppFailure? failure,
    bool? obscurePassword,
  }) => LoginState(
    status: status ?? this.status,
    failure: failure,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    notice: notice,
  );

  @override
  List<Object?> get props => [status, failure, obscurePassword, notice];
}
