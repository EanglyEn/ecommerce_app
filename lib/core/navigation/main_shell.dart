import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/app/shell/app_shell.dart';
import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/cart/ui/cart_screen.dart';
import 'package:ecommerce_app/features/explore/ui/explore_screen.dart';
import 'package:ecommerce_app/features/home/ui/home_screen.dart';
import 'package:ecommerce_app/features/profile/ui/profile_screen.dart';
import 'package:ecommerce_app/web/shell/web_shell.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _screens = [
    HomeScreen(),
    ExploreScreen(),
    CartScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final layout = AppLayout.of(context);
    void goTo(int index) => ref.read(shellTabProvider.notifier).state = index;

    final pages = IndexedStack(
      index: tab,
      children: [
        for (var i = 0; i < _screens.length; i++)
          HeroMode(enabled: i == tab, child: _screens[i]),
      ],
    );

    if (layout == ShellLayout.topBar) {
      return WebShell(
        currentIndex: tab,
        cartCount: cartCount,
        onTap: goTo,
        child: pages,
      );
    }
    return AppShell(
      sidebar: layout == ShellLayout.sidebar,
      currentIndex: tab,
      cartCount: cartCount,
      onTap: goTo,
      child: pages,
    );
  }
}
