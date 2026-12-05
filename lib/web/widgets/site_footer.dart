import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:ecommerce_app/features/profile/ui/help_center_sheet.dart';

class SiteFooter extends ConsumerWidget {
  const SiteFooter({super.key, this.onCategory});

  final ValueChanged<String>? onCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final categories =
        ref.watch(categoryListProvider).where((c) => c != 'All').toList();
    final navigator = Navigator.of(context);

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset('assets/branding/store-logo.png',
                  width: 32, height: 32, excludeFromSemantics: true),
            ),
            const SizedBox(width: 10),
            Text('Eangly Store',
                style: AppText.heading.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: colors.ink)),
          ],
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            'Electronics, footwear, accessories, home and fitness picks, chosen for everyday life.',
            style: AppText.body.copyWith(color: colors.muted, fontSize: 13.5),
          ),
        ),
      ],
    );

    final columns = [
      _FooterColumn(title: 'Shop', links: [
        for (final category in categories)
          _FooterLink(category, () => onCategory?.call(category)),
      ]),
      _FooterColumn(title: 'Account', links: [
        _FooterLink('My orders', () => navigator.pushNamed(AppRoutes.orders)),
        _FooterLink('Wishlist', () => navigator.pushNamed(AppRoutes.wishlist)),
        _FooterLink(
            'Addresses', () => navigator.pushNamed(AppRoutes.addresses)),
        _FooterLink('Settings', () => navigator.pushNamed(AppRoutes.settings)),
      ]),
      _FooterColumn(title: 'Help', links: [
        _FooterLink('Help center', () => showHelpCenterSheet(context)),
        _FooterLink('Notifications',
            () => navigator.pushNamed(AppRoutes.notifications)),
      ]),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
            child: LayoutBuilder(builder: (context, box) {
              final wide = box.maxWidth >= 860;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: brand),
                        for (final column in columns)
                          Expanded(flex: 2, child: column),
                      ],
                    )
                  else ...[
                    brand,
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 48,
                      runSpacing: 24,
                      children: columns,
                    ),
                  ],
                  const SizedBox(height: 32),
                  Divider(height: 1, color: colors.line),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text('© ${DateTime.now().year} Eangly Store',
                          style: AppText.body
                              .copyWith(color: colors.muted, fontSize: 13)),
                      Text('Demo store: no real payments are taken.',
                          style: AppText.body
                              .copyWith(color: colors.muted, fontSize: 13)),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<_FooterLink> links;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title,
            style: AppText.body.copyWith(
                color: colors.ink, fontSize: 14, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        ...links,
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: colors.muted,
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft,
          textStyle:
              AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}
