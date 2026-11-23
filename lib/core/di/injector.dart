import 'package:de9de9_scanner/core/config/app_config.dart';
import 'package:de9de9_scanner/core/di/modules/core_module.dart';
import 'package:de9de9_scanner/core/di/modules/feature_modules.dart';
import 'package:get_it/get_it.dart';

/// The app's service locator.
final sl = GetIt.instance;

/// Registers everything [sl] resolves. Features are lazy, so module order
/// does not matter once the core is in.
Future<void> initDependencies(AppConfig config) async {
  await registerCoreModule(sl, config);
  registerAuthModule(sl);
  registerHomeModule(sl);
  registerVisitModule(sl);
  registerSaleModule(sl);
  registerHistoryModule(sl);
  registerProfileModule(sl);
  registerStatementModule(sl);
}
