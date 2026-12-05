import 'package:flutter/material.dart';

import 'package:ecommerce_app/web/shell/web_top_bar.dart';

class WebShell extends StatelessWidget {
  const WebShell({
    super.key,
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
    required this.child,
  });

  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          WebTopBar(
            currentIndex: currentIndex,
            cartCount: cartCount,
            onTap: onTap,
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
