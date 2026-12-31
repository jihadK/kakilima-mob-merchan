import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/login_screens.dart';
import '../l10n/gen/app_localizations.dart';
import 'routes.dart';

export 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // 426 dari endpoint mana pun → H13 (tidak bisa ditutup).
  final refresh = ValueNotifier<int>(0);
  ref.listen(klUpdateRequiredProvider, (_, _) => refresh.value++);

  final router = GoRouter(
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
                // Token belum ada (KPT-119): selalu ke H02.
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
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
