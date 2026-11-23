import 'package:de9de9_scanner/core/network/dio_factory.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:de9de9_scanner/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:de9de9_scanner/features/auth/domain/repositories/auth_repository.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/login_use_case.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/logout_use_case.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/restore_session_use_case.dart';
import 'package:de9de9_scanner/features/auth/presentation/cubit/login_cubit.dart';
import 'package:de9de9_scanner/features/history/data/datasources/history_remote_data_source.dart';
import 'package:de9de9_scanner/features/history/data/repositories/history_repository_impl.dart';
import 'package:de9de9_scanner/features/history/domain/repositories/history_repository.dart';
import 'package:de9de9_scanner/features/history/domain/usecases/get_my_sales_use_case.dart';
import 'package:de9de9_scanner/features/history/presentation/cubit/history_cubit.dart';
import 'package:de9de9_scanner/features/home/data/datasources/agent_remote_data_source.dart';
import 'package:de9de9_scanner/features/home/data/repositories/agent_repository_impl.dart';
import 'package:de9de9_scanner/features/home/domain/repositories/agent_repository.dart';
import 'package:de9de9_scanner/features/home/domain/usecases/agent_day_use_cases.dart';
import 'package:de9de9_scanner/features/home/presentation/cubit/home_cubit.dart';
import 'package:de9de9_scanner/features/sale/data/datasources/pending_sale_local_data_source.dart';
import 'package:de9de9_scanner/features/sale/data/datasources/sale_remote_data_source.dart';
import 'package:de9de9_scanner/features/sale/data/repositories/sale_repository_impl.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/repositories/sale_repository.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/confirm_sale_use_case.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/pending_sale_use_cases.dart';
import 'package:de9de9_scanner/features/sale/presentation/cubit/confirm_sale_cubit.dart';
import 'package:de9de9_scanner/features/visit/data/datasources/visit_remote_data_source.dart';
import 'package:de9de9_scanner/features/visit/data/repositories/visit_repository_impl.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/domain/repositories/visit_repository.dart';
import 'package:de9de9_scanner/features/visit/domain/usecases/start_visit_use_case.dart';
import 'package:de9de9_scanner/features/visit/presentation/cubit/scan_cubit.dart';
import 'package:de9de9_scanner/features/visit/presentation/cubit/visit_cubit.dart';
import 'package:de9de9_scanner/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:de9de9_scanner/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:de9de9_scanner/features/profile/domain/repositories/profile_repository.dart';
import 'package:de9de9_scanner/features/profile/domain/usecases/update_profile_photo_use_case.dart';
import 'package:de9de9_scanner/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:de9de9_scanner/features/statement/data/datasources/statement_remote_data_source.dart';
import 'package:de9de9_scanner/features/statement/data/repositories/statement_repository_impl.dart';
import 'package:de9de9_scanner/features/statement/domain/repositories/statement_repository.dart';
import 'package:de9de9_scanner/features/statement/domain/usecases/get_monthly_statement_use_case.dart';
import 'package:de9de9_scanner/features/statement/presentation/cubit/statement_cubit.dart';
import 'package:get_it/get_it.dart';

// One function per feature, each registering data source → repository →
// use cases → cubits. Repositories and use cases are lazy singletons; cubits
// are factories (one per screen).

void registerAuthModule(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl(instanceName: DioName.public), sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), session: sl()),
    )
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl()))
    ..registerFactory(
      () => LoginCubit(sl(), notice: sl<AuthSession>().takeNotice()),
    );
}

void registerHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton<AgentRemoteDataSource>(
      () => AgentRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<AgentRepository>(() => AgentRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetAgentDayUseCase(sl()))
    ..registerLazySingleton(() => GetTodaySummaryUseCase(sl()))
    ..registerFactory(
      () => HomeCubit(
        getAgentDay: sl(),
        getTodaySummary: sl(),
        getPendingSale: sl(),
        watchPendingSale: sl(),
        watchCompletedSales: sl(),
      ),
    );
}

void registerVisitModule(GetIt sl) {
  sl
    ..registerLazySingleton<VisitRemoteDataSource>(
      () => VisitRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<VisitRepository>(() => VisitRepositoryImpl(sl()))
    ..registerLazySingleton(() => StartVisitUseCase(sl()))
    ..registerFactory(() => ScanCubit(startVisit: sl(), location: sl()))
    ..registerFactoryParam<VisitCubit, Visit, void>(
      (visit, _) => VisitCubit(
        visit,
        watchCompletedSales: sl(),
        getPendingSale: sl(),
        startVisit: sl(),
        location: sl(),
      ),
    );
}

void registerSaleModule(GetIt sl) {
  sl
    ..registerLazySingleton<SaleRemoteDataSource>(
      () => SaleRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<PendingSaleLocalDataSource>(
      () => PendingSaleLocalDataSourceImpl(sl()),
    )
    // A single instance: its receipt and pending-sale streams are shared by
    // every screen.
    ..registerLazySingleton<SaleRepository>(
      () => SaleRepositoryImpl(remote: sl(), local: sl(), session: sl()),
    )
    ..registerLazySingleton(() => ConfirmSaleUseCase(sl()))
    ..registerLazySingleton(() => GetPendingSaleUseCase(sl()))
    ..registerLazySingleton(() => WatchPendingSaleUseCase(sl()))
    ..registerLazySingleton(() => WatchCompletedSalesUseCase(sl()))
    ..registerFactoryParam<ConfirmSaleCubit, SaleDraft, void>(
      (draft, _) => ConfirmSaleCubit(sl(), draft),
    );
}

void registerHistoryModule(GetIt sl) {
  sl
    ..registerLazySingleton<HistoryRemoteDataSource>(
      () => HistoryRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetMySalesUseCase(sl()))
    ..registerFactory(() => HistoryCubit(sl()));
}

void registerProfileModule(GetIt sl) {
  sl
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => UpdateProfilePhotoUseCase(sl()))
    ..registerFactory(
      () => ProfileCubit(getAgentDay: sl(), updatePhoto: sl(), logout: sl()),
    );
}

void registerStatementModule(GetIt sl) {
  sl
    ..registerLazySingleton<StatementRemoteDataSource>(
      () => StatementRemoteDataSourceImpl(sl(instanceName: DioName.authorized)),
    )
    ..registerLazySingleton<StatementRepository>(
      () => StatementRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetMonthlyStatementUseCase(sl()))
    ..registerFactory(() => StatementCubit(sl()));
}
