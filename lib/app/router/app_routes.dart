import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meoul/app/router/placeholder_login_screen.dart';
import 'package:meoul/app/router/placeholder_screen.dart';
import 'package:meoul/app/router/tab_shell.dart';
import 'package:meoul/app/router/x9_not_found_screen.dart';

part 'app_routes.g.dart';

@TypedStatefulShellRoute<TabShellRoute>(
  branches: [
    TypedStatefulShellBranch<HomeBranch>(
      routes: [TypedGoRoute<HomeRoute>(path: '/home')],
    ),
    TypedStatefulShellBranch<PocketBranch>(
      routes: [TypedGoRoute<PocketRoute>(path: '/pocket')],
    ),
    TypedStatefulShellBranch<JourneyBranch>(
      routes: [TypedGoRoute<JourneyRoute>(path: '/journey')],
    ),
    TypedStatefulShellBranch<SettingsBranch>(
      routes: [TypedGoRoute<SettingsRoute>(path: '/settings')],
    ),
  ],
)
class TabShellRoute extends StatefulShellRouteData {
  const TabShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => TabShell(navigationShell: navigationShell);
}

class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

class PocketBranch extends StatefulShellBranchData {
  const PocketBranch();
}

class JourneyBranch extends StatefulShellBranchData {
  const JourneyBranch();
}

class SettingsBranch extends StatefulShellBranchData {
  const SettingsBranch();
}

class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '홈');
}

class PocketRoute extends GoRouteData with $PocketRoute {
  const PocketRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '보관함');
}

class JourneyRoute extends GoRouteData with $JourneyRoute {
  const JourneyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '여정');
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '설정');
}

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderScreen(title: '스플래시');
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaceholderLoginScreen();
}

@TypedGoRoute<NotFoundRoute>(path: '/not-found')
class NotFoundRoute extends GoRouteData with $NotFoundRoute {
  const NotFoundRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const NotFoundScreen();
}
