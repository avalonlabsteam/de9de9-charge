import 'package:de9de9_charge/core/config/app_config.dart';
import 'package:de9de9_charge/core/di/injector.dart';
import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/routing/app_router.dart';
import 'package:de9de9_charge/core/session/auth_session.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/theme/system_bars.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class De9de9ChargeApp extends StatefulWidget {
  const De9de9ChargeApp({super.key});

  @override
  State<De9de9ChargeApp> createState() => _De9de9ChargeAppState();
}

class _De9de9ChargeAppState extends State<De9de9ChargeApp> {
  late final GoRouter _router = createAppRouter(sl<AuthSession>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final devMode = sl<AppConfig>().isDevMode;
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        // Status and navigation bar icons that follow light / dark mode.
        final app = SystemBars(child: child ?? const SizedBox.shrink());
        return devMode
            ? Banner(
                message: 'DEV',
                location: BannerLocation.topStart,
                child: app,
              )
            : app;
      },
    );
  }
}

/// Shown instead of the app when it cannot start (no `.env`).
class BootErrorApp extends StatelessWidget {
  const BootErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
