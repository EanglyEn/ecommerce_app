import 'package:ecommerce_app/features/notification/ui/notification_screen.dart';
import 'package:ecommerce_app/features/auth/ui/auth_screen.dart';
import 'package:ecommerce_app/features/payment/ui/payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

import 'package:ecommerce_app/core/navigation/main_shell.dart';

import 'package:ecommerce_app/features/product/ui/product_detail_screen.dart';
import 'package:ecommerce_app/features/product/ui/see_all_products_screen.dart';
import 'package:ecommerce_app/features/wishlist/ui/wishlist_screen.dart';
import 'package:ecommerce_app/features/order/ui/orders_screen.dart';
import 'package:ecommerce_app/features/order/ui/order_detail_screen.dart';
import 'package:ecommerce_app/features/address/ui/addresses_screen.dart';
import 'package:ecommerce_app/features/settings/ui/settings_screen.dart';

class AppRoutes {
  static const home = '/';
  static const productDetail = '/product-detail';
  static const seeAll = '/see-all';
  static const wishlist = '/wishlist';
  static const orders = '/orders';
  static const orderDetail = '/order-detail';
  static const addresses = '/addresses';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const auth = '/auth';
  static const forgotPassword = '/forgot-password';
  static const payment = '/payment';
}

class SeeAllArgs {
  final String title;
  final List<Product> products;

  const SeeAllArgs({
    required this.title,
    required this.products,
  });
}

class AppRouter {
  static Route onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.auth:
        return MaterialPageRoute(builder: (_) => const AuthScreen());

      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      case AppRoutes.payment:
        return MaterialPageRoute(builder: (_) => const PaymentScreen());

      // ============================================================
      // HOME
      // ============================================================
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const MainShell(),
        );

      // ============================================================
      // PRODUCT DETAIL
      // ============================================================
      case AppRoutes.productDetail:
        final product = settings.arguments;
        if (product is! Product) return _homeRoute();

        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
            product: product,
          ),
        );

      // ============================================================
      // SEE ALL PRODUCTS
      // ============================================================
      case AppRoutes.seeAll:
        final args = settings.arguments;
        if (args is! SeeAllArgs) return _homeRoute();

        return MaterialPageRoute(
          builder: (_) => SeeAllProductsScreen(
            title: args.title,
            products: args.products,
          ),
        );

      // ============================================================
      // WISHLIST
      // ============================================================
      case AppRoutes.wishlist:
        return MaterialPageRoute(
          builder: (_) => const WishlistScreen(),
        );

      // ============================================================
      // ORDERS
      // ============================================================
      case AppRoutes.orders:
        return MaterialPageRoute(
          builder: (_) => const OrdersScreen(),
        );

      case AppRoutes.orderDetail:
        final order = settings.arguments;
        if (order is! Order) return _homeRoute();
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(order: order),
        );

      // ============================================================
      // ADDRESSES
      // ============================================================
      case AppRoutes.addresses:
        return MaterialPageRoute(
          builder: (_) => const AddressesScreen(),
        );

      // ============================================================
      // SETTINGS
      // ============================================================
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );

      // ============================================================
      // NOTIFICATIONS
      // ============================================================
      case AppRoutes.notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationScreen(),
        );

      // ============================================================
      // UNKNOWN ROUTE
      // ============================================================
      default:
        return _homeRoute();
    }
  }

  static const _needsArguments = {
    AppRoutes.productDetail,
    AppRoutes.seeAll,
    AppRoutes.orderDetail,
  };

  static const _knownRoutes = {
    AppRoutes.auth,
    AppRoutes.forgotPassword,
    AppRoutes.payment,
    AppRoutes.wishlist,
    AppRoutes.orders,
    AppRoutes.addresses,
    AppRoutes.settings,
    AppRoutes.notifications,
  };

  static List<Route<dynamic>> initialRoutes(String name) {
    final home = _homeRoute();
    if (_needsArguments.contains(name) || !_knownRoutes.contains(name)) {
      return [home];
    }
    return [home, onGenerateRoute(RouteSettings(name: name))];
  }

  static Route _homeRoute() => MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.home),
        builder: (_) => const MainShell(),
      );
}