import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/shared/entity/entity.dart';

const _adminPath = '/admin';

String? redirectByAuth({
  required AsyncValue<User?> session,
  required bool isAdmin,
  required String path,
}) {
  final splash = const SplashRoute().location;
  final login = const LoginRoute().location;
  final home = const HomeRoute().location;

  if (session.isLoading) return path == splash ? null : splash;
  if (path == const NotFoundRoute().location) return null;

  if (session.hasError || session.value == null) {
    return path == login ? null : login;
  }
  if (path == splash || path == login) return home;

  final isAdminPath = path == _adminPath || path.startsWith('$_adminPath/');
  return isAdminPath && !isAdmin ? home : null;
}
