import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/app/router/guards.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final sessionChanges = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);

  final router = GoRouter(
    initialLocation: const SplashRoute().location,
    routes: $appRoutes,
    refreshListenable: sessionChanges,
    redirect: (context, state) => redirectByAuth(
      session: ref.read(sessionProvider),
      isAdmin: ref.read(isAdminProvider),
      path: state.uri.path,
    ),
    onException: (context, state, router) =>
        router.go(const NotFoundRoute().location),
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
}
