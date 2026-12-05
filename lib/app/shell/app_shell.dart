import 'package:flutter/material.dart';

import 'package:ecommerce_app/app/shell/app_navigation.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.sidebar,
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
    required this.child,
  });

  final bool sidebar;
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (sidebar) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSidebar(
              currentIndex: currentIndex,
              cartCount: cartCount,
              onTap: onTap,
            ),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: AppBottomBar(
        currentIndex: currentIndex,
        cartCount: cartCount,
        onTap: onTap,
      ),
    );
  }
}
