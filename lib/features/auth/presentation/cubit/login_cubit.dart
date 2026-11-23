import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/login_use_case.dart';
import 'package:de9de9_scanner/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Signs the agent in. On success the session opens and the router leaves the
/// login screen by itself.
class LoginCubit extends Cubit<LoginState> {
  /// [notice]: why the agent was signed out, shown until they try again.
  LoginCubit(this._login, {String? notice}) : super(LoginState(notice: notice));

  final LoginUseCase _login;

  void togglePasswordVisibility() => emit(
    state.copyWith(
      obscurePassword: !state.obscurePassword,
      failure: state.failure,
    ),
  );

  Future<void> submit({required String login, required String password}) async {
    if (state.isSubmitting) return;
    emit(
      LoginState(
        status: LoginStatus.submitting,
        obscurePassword: state.obscurePassword,
      ),
    );

    final result = await _login(login: login, password: password);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(state.copyWith(status: LoginStatus.idle));
      case Failure(:final failure):
        emit(state.copyWith(status: LoginStatus.failure, failure: failure));
    }
  }
}
