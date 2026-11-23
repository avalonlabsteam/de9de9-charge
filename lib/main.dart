import 'package:de9de9_scanner/app.dart';
import 'package:de9de9_scanner/core/config/app_config.dart';
import 'package:de9de9_scanner/core/di/injector.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/restore_session_use_case.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppConfig config;
  try {
    config = await AppConfig.load();
  } catch (e, stackTrace) {
    AppLogger.e('[Main] cannot read .env', error: e, stackTrace: stackTrace);
    runApp(
      const BootErrorApp(
        message: 'Configuration manquante (.env). Contactez le support.',
      ),
    );
    return;
  }
  AppLogger.enabled = config.logsEnabled;
  AppLogger.i(
    '[Boot] ${config.isDevMode ? 'DEV' : 'PROD'} server: ${config.baseUrl}',
  );

  Intl.defaultLocale = 'fr';
  await Future.wait([
    initializeDateFormatting('fr'),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ]);

  await initDependencies(config);
  // Read the stored session before the first frame, so the router opens
  // straight on home or on login.
  await sl<RestoreSessionUseCase>()();

  runApp(const ScannerApp());
}
