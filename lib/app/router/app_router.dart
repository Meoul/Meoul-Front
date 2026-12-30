import 'package:go_router/go_router.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/app/router/x9_not_found_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: const HomeRoute().location,
    routes: $appRoutes,
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
}
