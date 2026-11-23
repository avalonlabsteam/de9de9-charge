import 'package:de9de9_scanner/core/di/injector.dart';
import 'package:de9de9_scanner/core/routing/app_routes.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/features/auth/presentation/cubit/login_cubit.dart';
import 'package:de9de9_scanner/features/auth/presentation/screens/login_screen.dart';
import 'package:de9de9_scanner/features/history/presentation/cubit/history_cubit.dart';
import 'package:de9de9_scanner/features/history/presentation/screens/history_screen.dart';
import 'package:de9de9_scanner/features/home/presentation/cubit/home_cubit.dart';
import 'package:de9de9_scanner/features/home/presentation/screens/home_screen.dart';
import 'package:de9de9_scanner/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:de9de9_scanner/features/profile/presentation/screens/profile_screen.dart';
import 'package:de9de9_scanner/features/sale/presentation/confirm_sale_args.dart';
import 'package:de9de9_scanner/features/sale/presentation/cubit/confirm_sale_cubit.dart';
import 'package:de9de9_scanner/features/sale/presentation/screens/confirm_sale_screen.dart';
import 'package:de9de9_scanner/features/statement/presentation/cubit/statement_cubit.dart';
import 'package:de9de9_scanner/features/statement/presentation/screens/statement_screen.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/presentation/cubit/scan_cubit.dart';
import 'package:de9de9_scanner/features/visit/presentation/cubit/visit_cubit.dart';
import 'package:de9de9_scanner/features/visit/presentation/screens/scan_screen.dart';
import 'package:de9de9_scanner/features/visit/presentation/screens/visit_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The route table. The session decides between the login screen and the
/// rest: when it closes (logout, suspension, refused refresh) the router
/// sends the agent back to login on its own.
GoRouter createAppRouter(AuthSession session) => GoRouter(
  initialLocation: AppRoutes.home,
  refreshListenable: session,
  redirect: (context, state) {
    final atLogin = state.matchedLocation == AppRoutes.login;
    if (!session.isAuthenticated) return atLogin ? null : AppRoutes.login;
    if (atLogin) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      pageBuilder: (context, state) => _page(
        state,
        BlocProvider(
          create: (_) => sl<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (context, state) => _page(
        state,
        BlocProvider(
          create: (_) => sl<HomeCubit>()..load(),
          child: const HomeScreen(),
        ),
      ),
      routes: [
        GoRoute(
          path: _child(AppRoutes.scan),
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (_) => sl<ScanCubit>(),
              child: const ScanScreen(),
            ),
          ),
        ),
        GoRoute(
          path: _child(AppRoutes.visit),
          // Opened only with its visit (lost after a restart: back home).
          redirect: (context, state) =>
              state.extra is Visit ? null : AppRoutes.home,
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (_) => sl<VisitCubit>(param1: state.extra as Visit),
              child: const VisitScreen(),
            ),
          ),
        ),
        GoRoute(
          path: _child(AppRoutes.sale),
          redirect: (context, state) =>
              state.extra is ConfirmSaleArgs ? null : AppRoutes.home,
          pageBuilder: (context, state) {
            final args = state.extra as ConfirmSaleArgs;
            return _page(
              state,
              BlocProvider(
                create: (_) => sl<ConfirmSaleCubit>(param1: args.draft),
                child: ConfirmSaleScreen(fromVisit: args.fromVisit),
              ),
            );
          },
        ),
        GoRoute(
          path: _child(AppRoutes.history),
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (_) => sl<HistoryCubit>()..load(),
              child: const HistoryScreen(),
            ),
          ),
        ),
        GoRoute(
          path: _child(AppRoutes.profile),
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (_) => sl<ProfileCubit>()..load(),
              child: const ProfileScreen(),
            ),
          ),
        ),
        GoRoute(
          path: _child(AppRoutes.statement),
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (_) => sl<StatementCubit>()..load(),
              child: const StatementScreen(),
            ),
          ),
        ),
      ],
    ),
  ],
);

/// `/home/scan` → `scan`.
String _child(String path) => path.substring(path.lastIndexOf('/') + 1);

/// Built explicitly: go_router only detects `package:flutter/material.dart`'s
/// app, not `material_ui`'s, and would otherwise drop the page transitions.
Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage<void>(key: state.pageKey, child: child);
