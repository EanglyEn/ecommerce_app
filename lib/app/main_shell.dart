// ignore_for_file: deprecated_member_use

import 'package:ecommerce_app/features/category/ui/category_screen.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/app/theme/theme.dart';
import 'package:ecommerce_app/features/profile/ui/profile_screen.dart';
import 'package:ecommerce_app/features/cart/ui/cart_screen.dart';
import 'package:ecommerce_app/features/home/ui/home_screen.dart';

final shellTabProvider = StateProvider<int>((ref) => 0);

void goShopping(BuildContext context, WidgetRef ref) {
  ref.read(shellTabProvider.notifier).state = 0;
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  void _goTo(int index) {
    ref.read(shellTabProvider.notifier).state = index;
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final tab = ref.watch(shellTabProvider);
    final cartCount = ref.watch(
      cartItemCountProvider,
    );

    final width = MediaQuery.sizeOf(
      context,
    ).width;

    final isDesktop = width >= 1024;

    final screens = [
      const HomeScreen(),
      const ExploreScreen(),
      const CartScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DesktopSidebar(
                  currentIndex: tab,
                  cartCount: cartCount,
                  onTap: _goTo,
                ),
                Expanded(
                  child: IndexedStack(
                    index: tab,
                    children: [
                      for (int i = 0; i < screens.length; i++)
                        HeroMode(
                          enabled: i == tab,
                          child: screens[i],
                        ),
                    ],
                  ),
                ),
              ],
            )
          : IndexedStack(
              index: tab,
              children: [
                for (int i = 0; i < screens.length; i++)
                  HeroMode(
                    enabled: i == tab,
                    child: screens[i],
                  ),
              ],
            ),
      bottomNavigationBar: isDesktop
          ? null
          : _MobileNavigationBar(
              currentIndex: tab,
              cartCount: cartCount,
              onTap: _goTo,
            ),
    );
  }
}

// =============================================================================
// DESKTOP SIDEBAR
// =============================================================================

class _DesktopSidebar extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;

  const _DesktopSidebar({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors = AppColors.of(context);

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          right: BorderSide(
            color: colors.line.withOpacity(0.55),
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // =============================================================
            // LOGO
            // =============================================================

            Padding(
              padding: const EdgeInsets.fromLTRB(
                22,
                22,
                22,
                30,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/branding/store-logo.png',
                      width: 44,
                      height: 44,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Text(
                      'Eangly Store',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading.copyWith(
                        color: colors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =============================================================
            // NAVIGATION
            // =============================================================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
              ),
              child: Column(
                children: [
                  _DesktopNavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    selected: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _DesktopNavItem(
                    icon: Icons.explore_rounded,
                    label: 'Explore',
                    selected: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  _DesktopNavItem(
                    icon: Icons.shopping_bag_rounded,
                    label: 'Cart',
                    selected: currentIndex == 2,
                    badgeCount: cartCount,
                    onTap: () => onTap(2),
                  ),
                  _DesktopNavItem(
                    icon: Icons.person_rounded,
                    label: 'Account',
                    selected: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// DESKTOP NAV ITEM
// =============================================================================

class _DesktopNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _DesktopNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 6,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            15,
          ),
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 280,
            ),
            curve: Curves.easeOutCubic,
            height: 52,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.brand.withOpacity(
                      0.10,
                    )
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(
                15,
              ),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0.92,
                        end: selected ? 1.0 : 0.95,
                      ),
                      duration: const Duration(
                        milliseconds: 250,
                      ),
                      curve: Curves.easeOutBack,
                      builder: (
                        context,
                        scale,
                        child,
                      ) {
                        return Transform.scale(
                          scale: scale,
                          child: Icon(
                            icon,
                            size: 22,
                            color: selected ? AppColors.brand : colors.muted,
                          ),
                        );
                      },
                    ),
                    if (badgeCount > 0)
                      Positioned(
                        right: -10,
                        top: -8,
                        child: _Badge(
                          count: badgeCount,
                        ),
                      ),
                  ],
                ),
                const SizedBox(
                  width: 14,
                ),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(
                      milliseconds: 220,
                    ),
                    style: AppText.label.copyWith(
                      color: selected ? AppColors.brand : colors.ink,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    child: Text(label),
                  ),
                ),
                if (selected)
                  Container(
                    width: 4,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavigationBar extends StatelessWidget {
  const _MobileNavigationBar({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: dark
                              ? Colors.white.withValues(alpha: 0.08)
                              : colors.line),
                    ),
                    child: Row(
                      children: [
                        for (final (i, item) in _items.indexed)
                          Expanded(
                            flex: currentIndex == i ? 5 : 3,
                            child: _MobileNavItem(
                              icon: item.icon,
                              activeIcon: item.activeIcon,
                              label: item.label,
                              selected: currentIndex == i,
                              count: i == 2 ? cartCount : 0,
                              onTap: () => onTap(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    (
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
    ),
    (
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Cart',
    ),
    (
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Account',
    ),
  ];
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final inactive = Color.lerp(colors.surface, colors.ink, 0.65)!;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 0),
              decoration: BoxDecoration(
                color: selected ? AppColors.brandDark : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? activeIcon : icon,
                        size: 23,
                        color: selected ? Colors.white : inactive,
                      ),
                      if (count > 0)
                        Positioned(
                          right: -8,
                          top: -6,
                          child: _Badge(count: count),
                        ),
                    ],
                  ),
                  if (selected) ...[
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        softWrap: false,
                        style: AppText.label.copyWith(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// BADGE
// =============================================================================

class _Badge extends StatelessWidget {
  final int count;

  const _Badge({
    required this.count,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0.5,
        end: 1.0,
      ),
      duration: const Duration(
        milliseconds: 300,
      ),
      curve: Curves.easeOutBack,
      builder: (
        context,
        scale,
        child,
      ) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(
          3,
        ),
        constraints: const BoxConstraints(
          minWidth: 16,
          minHeight: 16,
        ),
        decoration: const BoxDecoration(
          color: AppColors.brand,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
