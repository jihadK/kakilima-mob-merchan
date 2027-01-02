import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/auth/presentation/login_screens.dart';
import '../features/catalog/presentation/catalog_screen.dart';
import '../features/catalog/presentation/product_form_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/permission_screens.dart';
import '../features/location/presentation/proto_log_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/spots/presentation/spot_edit_screen.dart';
import '../features/spots/presentation/spots_screen.dart';
import '../l10n/gen/app_localizations.dart';
import 'dev_flags.dart';
import 'routes.dart';
import 'shell.dart';

export 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // 426 dari endpoint mana pun → H13 (tidak bisa ditutup).
  final refresh = ValueNotifier<int>(0);
  ref.listen(klUpdateRequiredProvider, (_, _) => refresh.value++);
  final demo = ref.read(merchantDevFlagsProvider).demo;

  GoRoute full(String path, Widget Function(GoRouterState s) build) => GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    builder: (_, s) => build(s),
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      if (ref.read(klUpdateRequiredProvider) &&
          state.matchedLocation != AppRoutes.update) {
        return AppRoutes.update;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => KlSplashScreen(
          merchant: true,
          badge: AppLocalizations.of(context).splashBadge,
          onResult: (context, result) => context.go(
            result is KlStartupUpdateRequired
                ? AppRoutes.update
                // Token pedagang belum ada (KPT-119): selalu ke H02, kecuali
                // mode demo dev yang memakai data palsu di repository.
                : demo
                ? AppRoutes.home
                : AppRoutes.login,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const MerchantLoginScreen(),
        routes: [
          GoRoute(
            path: 'kode',
            builder: (_, state) {
              final phone = state.extra;
              if (phone is! KlPhone) return const MerchantLoginScreen();
              return MerchantOtpScreen(phone: phone);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.update,
        builder: (context, _) => KlUpdateRequiredScreen(
          appName: AppLocalizations.of(context).appName,
          storeUrl:
              ref.read(klAppConfigProvider)?.app.playStoreUrl ??
              merchantPlayStoreUrl,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MerchantShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.catalog,
                builder: (_, _) => const CatalogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (_, _) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (_, _) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      full(AppRoutes.productNew, (_) => const ProductFormScreen()),
      full(
        '/dagangan/:id',
        (s) =>
            ProductFormScreen(productId: int.tryParse(s.pathParameters['id']!)),
      ),
      full(AppRoutes.settings, (_) => const SettingsScreen()),
      full(AppRoutes.spots, (_) => const SpotsScreen()),
      full(
        '/akun/tempat/:id',
        (s) => SpotEditScreen(spotId: int.parse(s.pathParameters['id']!)),
      ),
      full(AppRoutes.protoLog, (_) => const ProtoLogScreen()),
      full(AppRoutes.permission, (_) => const LocationPermissionScreen()),
      full(
        AppRoutes.backgroundPermission,
        (_) => const BackgroundPermissionScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
