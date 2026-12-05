import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/notification/provider/notification_provider.dart';

class WebTopBar extends ConsumerWidget {
  const WebTopBar({
    super.key,
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final user = ref.watch(authProvider);
    final unread = ref.watch(hasUnreadNotificationProvider);
    final roomy = MediaQuery.sizeOf(context).width >= 980;

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: SizedBox(
                height: 68,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    children: [
                      _Brand(onTap: () => onTap(0)),
                      SizedBox(width: roomy ? 36 : 20),
                      _NavLink(
                        label: 'Home',
                        selected: currentIndex == 0,
                        onTap: () => onTap(0),
                      ),
                      _NavLink(
                        label: 'Explore',
                        selected: currentIndex == 1,
                        onTap: () => onTap(1),
                      ),
                      const Spacer(),
                      _BarIcon(
                        tooltip: 'Notifications',
                        icon: Icons.notifications_none_rounded,
                        dot: unread,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.notifications),
                      ),
                      const SizedBox(width: 6),
                      _BarIcon(
                        tooltip: 'Wishlist',
                        icon: Icons.favorite_border_rounded,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.wishlist),
                      ),
                      const SizedBox(width: 10),
                      _CartButton(
                        count: cartCount,
                        selected: currentIndex == 2,
                        showLabel: roomy,
                        onTap: () => onTap(2),
                      ),
                      const SizedBox(width: 10),
                      if (user == null)
                        OutlinedButton(
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.auth),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Sign in'),
                        )
                      else
                        _AccountButton(
                          name: user.name,
                          selected: currentIndex == 3,
                          showName: roomy,
                          onTap: () => onTap(3),
                        ),
                      if (user == null) ...[
                        const SizedBox(width: 6),
                        _BarIcon(
                          tooltip: 'Account',
                          icon: Icons.person_outline_rounded,
                          selected: currentIndex == 3,
                          onTap: () => onTap(3),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      label: 'Eangly Store home',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset('assets/branding/store-logo.png',
                    width: 36, height: 36, excludeFromSemantics: true),
              ),
              const SizedBox(width: 10),
              Text(
                'Eangly Store',
                style: AppText.heading.copyWith(
                  color: colors.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: colors.bg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppText.body.copyWith(
                    color: selected ? colors.ink : colors.muted,
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 3,
                  width: selected ? 22 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(3),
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

class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.dot = false,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: selected ? colors.bg : Colors.transparent,
        foregroundColor: selected ? AppColors.brand : colors.ink,
        minimumSize: const Size(42, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Badge(
        isLabelVisible: dot,
        smallSize: 8,
        backgroundColor: AppColors.brand,
        child: Icon(icon, size: 23),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({
    required this.count,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final icon = Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: selected ? Colors.white : AppColors.brand,
      textColor: selected ? AppColors.brandDark : Colors.white,
      child: const Icon(Icons.shopping_bag_outlined, size: 21),
    );
    return Tooltip(
      message: count == 0 ? 'Cart' : 'Cart, $count items',
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: selected ? AppColors.brandDark : colors.ink,
          foregroundColor: selected ? Colors.white : colors.surface,
          minimumSize: const Size(42, 42),
          padding: EdgeInsets.symmetric(horizontal: showLabel ? 16 : 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            if (showLabel) ...[
              const SizedBox(width: 10),
              const Text('Cart'),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton({
    required this.name,
    required this.selected,
    required this.showName,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final bool showName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Tooltip(
      message: 'Account',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: EdgeInsets.fromLTRB(4, 4, showName ? 14 : 4, 4),
          decoration: BoxDecoration(
            color: selected ? colors.bg : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brand,
                child: Text(initial,
                    style: AppText.body.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w900)),
              ),
              if (showName) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(
                        color: colors.ink, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
