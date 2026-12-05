import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/core/widgets/discount_badge.dart';
import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/motion.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

class ProductShelf extends StatelessWidget {
  const ProductShelf({
    super.key,
    required this.title,
    required this.products,
    this.padding = EdgeInsets.zero,
    this.trailing,
    this.replaceRoute = false,
  });

  final String title;
  final List<Product> products;
  final EdgeInsets padding;
  final Widget? trailing;
  final bool replaceRoute;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final height = 136 + 62 * scale.clamp(1.0, 2.0) + 18;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(left: padding.left, right: padding.right),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.heading.copyWith(
                    fontSize: 18,
                    color: colors.ink,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(padding.left, 8, padding.right, 10),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _ShelfItem(
              product: products[index],
              onTap: () {
                final navigator = Navigator.of(context);
                if (replaceRoute) {
                  navigator.pushReplacementNamed(AppRoutes.productDetail,
                      arguments: products[index]);
                } else {
                  navigator.pushNamed(AppRoutes.productDetail,
                      arguments: products[index]);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ShelfItem extends StatelessWidget {
  const _ShelfItem({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return HoverLift(
        radius: 16,
        child: PressScale(
          child: SizedBox(
            width: 136,
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            product.imageAsset,
                            frameBuilder: loadingImageFrame,
                            fit: BoxFit.cover,
                            cacheWidth: decodeWidth(context, 136),
                            excludeFromSemantics: true,
                            errorBuilder: (_, __, ___) => ColoredBox(
                              color: colors.bg,
                              child: Icon(Icons.image_outlined,
                                  color: colors.muted),
                            ),
                          ),
                          if (product.hasDiscount)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: DiscountBadge(
                                  percent: product.discountPercent,
                                  fontSize: 10.5),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body.copyWith(
                                color: colors.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '\$${product.discountedPrice.toStringAsFixed(2)}',
                                    maxLines: 1,
                                    style: AppText.body.copyWith(
                                      color: colors.ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.star_rounded,
                                    size: 13, color: Color(0xFFE09909)),
                                Text(
                                  '${product.rating}',
                                  style: AppText.label.copyWith(
                                      color: colors.muted, fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}
