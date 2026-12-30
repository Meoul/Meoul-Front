import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meoul/app/router/placeholder_screen.dart';

part 'app_routes.g.dart';

@TypedGoRoute<HomeRoute>(path: '/home')
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '홈');
}
