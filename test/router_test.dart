import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('web deep links without route data open home only', () {
    for (final name in [
      AppRoutes.productDetail,
      AppRoutes.seeAll,
      AppRoutes.orderDetail,
      '/does-not-exist',
      AppRoutes.home,
    ]) {
      final routes = AppRouter.initialRoutes(name);
      expect(routes, hasLength(1), reason: name);
      expect(routes.single.settings.name, AppRoutes.home, reason: name);
    }
  });

  test('web deep links to standalone pages keep home underneath', () {
    final routes = AppRouter.initialRoutes(AppRoutes.settings);
    expect(routes, hasLength(2));
    expect(routes.first.settings.name, AppRoutes.home);
  });

  test('pages opened without their data fall back to home', () {
    final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.productDetail));
    expect(route.settings.name, AppRoutes.home);
  });
}
