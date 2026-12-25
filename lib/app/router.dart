import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/welcome/presentation/welcome_screen.dart';

/// Nama rute terpusat agar navigasi tidak memakai string lepas.
abstract final class AppRoutes {
  static const welcome = '/';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
