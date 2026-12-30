import 'package:go_router/go_router.dart';
import 'package:meoul/app/router/app_routes.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: const HomeRoute().location,
    routes: $appRoutes,
    onException: (context, state, router) =>
        router.go(const NotFoundRoute().location),
  );
}
