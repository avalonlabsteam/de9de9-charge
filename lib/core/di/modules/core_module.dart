import 'package:de9de9_scanner/core/config/app_config.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/core/network/auth_interceptor.dart';
import 'package:de9de9_scanner/core/network/dio_factory.dart';
import 'package:de9de9_scanner/core/network/retry_interceptor.dart';
import 'package:de9de9_scanner/core/network/token_refresher.dart';
import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/session/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Config, storage, session and the three HTTP clients.
Future<void> registerCoreModule(GetIt sl, AppConfig config) async {
  final prefs = await SharedPreferences.getInstance();
  final tokens = SecureTokenStorage();
  await tokens.wipeIfFreshInstall(prefs);
  final install = await AppInstall.load(
    SecureTokenStorage.platformStorage,
    version: await AppInstall.buildVersion(),
  );

  sl
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<TokenStorage>(tokens)
    ..registerSingleton<AppInstall>(install)
    ..registerSingleton<AuthSession>(AuthSession(tokens))
    ..registerLazySingleton<LocationService>(LocationService.new);

  // No interceptors: used only by the refresh itself.
  sl.registerLazySingleton<Dio>(
    () => DioFactory.create(config),
    instanceName: DioName.bare,
  );

  // Login.
  sl.registerLazySingleton<Dio>(() {
    final dio = DioFactory.create(config);
    return dio..interceptors.add(RetryInterceptor(dio));
  }, instanceName: DioName.public);

  sl.registerLazySingleton<TokenRefresher>(
    () => TokenRefresher(
      dio: sl(instanceName: DioName.bare),
      session: sl(),
      install: sl(),
    ),
  );

  // Everything else. Retry first, so a transport hiccup is absorbed before
  // the auth logic sees the error.
  sl.registerLazySingleton<Dio>(() {
    final dio = DioFactory.create(config);
    return dio
      ..interceptors.addAll([
        RetryInterceptor(dio),
        AuthInterceptor(dio: dio, session: sl(), refresher: sl()),
      ]);
  }, instanceName: DioName.authorized);
}
