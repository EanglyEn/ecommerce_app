// ignore_for_file: deprecated_member_use

import 'package:ecommerce_app/features/category/ui/category_screen.dart';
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
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (final (i, item) in _items.indexed)
                Expanded(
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
    final accent = Theme.of(context).brightness == Brightness.dark
        ? AppColors.brand
        : AppColors.brandDark;
    final inactive = Color.lerp(colors.surface, colors.ink, 0.75)!;

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 44,
                      height: 27,
                      decoration: BoxDecoration(
                        color: selected
                            ? accent.withValues(alpha: 0.10)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        selected ? activeIcon : icon,
                        size: 22,
                        color: selected ? accent : inactive,
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                          right: 0, top: -3, child: _Badge(count: count)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.label.copyWith(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? accent : inactive,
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
