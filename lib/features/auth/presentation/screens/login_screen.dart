import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/widgets/gradient_button.dart';
import 'package:de9de9_scanner/core/widgets/info_banner.dart';
import 'package:de9de9_scanner/features/auth/presentation/cubit/login_cubit.dart';
import 'package:de9de9_scanner/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    context.read<LoginCubit>().submit(
      login: _login.text,
      password: _password.text,
    );
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? AppStrings.fieldRequired : null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LoginCubit, LoginState>(
          builder: (context, state) {
            final failure = state.failure;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/images/logo.png', height: 132),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.loginTitle,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 28),
                          if (failure != null) ...[
                            InfoBanner(
                              tone: InfoBannerTone.danger,
                              message: failure.message,
                            ),
                            const SizedBox(height: 16),
                          ] else if (state.notice != null) ...[
                            InfoBanner(
                              tone: InfoBannerTone.warning,
                              message: state.notice!,
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            controller: _login,
                            enabled: !state.isSubmitting,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                              AutofillHints.telephoneNumber,
                            ],
                            decoration: const InputDecoration(
                              labelText: AppStrings.loginField,
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: _required,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _password,
                            enabled: !state.isSubmitting,
                            obscureText: state.obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: AppStrings.passwordField,
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                              ),
                              suffixIcon: IconButton(
                                onPressed: context
                                    .read<LoginCubit>()
                                    .togglePasswordVisibility,
                                icon: Icon(
                                  state.obscurePassword
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                ),
                              ),
                            ),
                            validator: _required,
                          ),
                          const SizedBox(height: 28),
                          GradientButton(
                            label: AppStrings.loginButton,
                            loading: state.isSubmitting,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppStrings.loginHelp,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
