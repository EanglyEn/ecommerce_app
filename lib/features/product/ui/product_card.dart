import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/motion.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/wishlist/provider/wishlist_provider.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/core/widgets/discount_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final secondary =
        Color.alphaBlend(colors.ink.withValues(alpha: 0.70), colors.surface);
    final quantity = ref.watch(cartProvider.select((items) {
      for (final item in items) {
        if (item.key == product.id) return item.quantity;
      }
      return 0;
    }));
    final saved = ref.watch(wishlistProvider.select(
      (items) => items.any((item) => item.id == product.id),
    ));

    final textScaler = MediaQuery.textScalerOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return HoverLift(
        child: FadeSlideIn(
            onceKey: product.id,
            child: PressScale(
                child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: dark
                    ? null
                    : [
                        BoxShadow(
                          color:
                              const Color(0xFF1B1B2F).withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            LayoutBuilder(
                              builder: (context, box) => Hero(
                                tag: 'product-image-${product.id}',
                                child: Image.asset(
                                  product.imageAsset,
                                  frameBuilder: loadingImageFrame,
                                  fit: BoxFit.cover,
                                  cacheWidth:
                                      decodeWidth(context, box.maxWidth),
                                  excludeFromSemantics: true,
                                  errorBuilder: (context, error, stack) =>
                                      ColoredBox(
                                    color: colors.bg,
                                    child: Icon(Icons.image_outlined,
                                        color: colors.muted),
                                  ),
                                ),
                              ),
                            ),
                            if (product.hasDiscount)
                              Positioned(
                                top: 10,
                                left: 10,
                                child: DiscountBadge(
                                    percent: product.discountPercent),
                              ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: _PhotoButton(
                                icon: saved
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                label: saved
                                    ? 'Remove ${product.name} from wishlist'
                                    : 'Save ${product.name} to wishlist',
                                foreground: saved
                                    ? AppColors.brandDark
                                    : const Color(0xFF222128),
                                background: Colors.white,
                                onPressed: () => ref
                                    .read(wishlistProvider.notifier)
                                    .toggle(product),
                              ),
                            ),
                            Positioned(
                              right: quantity == 0 ? 0 : 6,
                              bottom: quantity == 0 ? 0 : 6,
                              child: quantity == 0
                                  ? _PhotoButton(
                                      icon: Icons.add_rounded,
                                      label: product.hasOptions
                                          ? 'Choose options for ${product.name}'
                                          : 'Add ${product.name} to cart',
                                      foreground: Colors.white,
                                      background: AppColors.brandDark,
                                      onPressed: product.hasOptions
                                          ? onTap
                                          : () => ref
                                              .read(cartControllerProvider)
                                              .addProduct(product),
                                    )
                                  : QuantityStepper(
                                      quantity: quantity,
                                      onDecrement: () => ref
                                          .read(cartControllerProvider)
                                          .decrementQuantity(product.id),
                                      onIncrement: () => ref
                                          .read(cartControllerProvider)
                                          .incrementQuantity(product.id),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    product.category,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: AppText.label.copyWith(
                                        color: secondary,
                                        fontSize: 11,
                                        height: 1.2),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Semantics(
                                  label: 'Rating ${product.rating} out of 5',
                                  excludeSemantics: true,
                                  child: Row(children: [
                                    const Icon(Icons.star_rounded,
                                        color: Color(0xFFE09909), size: 13),
                                    const SizedBox(width: 2),
                                    Text('${product.rating}',
                                        style: AppText.label.copyWith(
                                            color: colors.ink,
                                            fontSize: 11,
                                            height: 1.2)),
                                  ]),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            SizedBox(
                              height: textScaler.scale(15) * 1.16 * 2 + 1,
                              child: Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body.copyWith(
                                    color: colors.ink,
                                    fontSize: 15,
                                    height: 1.16,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '\$${product.discountedPrice.toStringAsFixed(2)}',
                                  style: AppText.body.copyWith(
                                      fontSize: 17,
                                      height: 1.15,
                                      fontWeight: FontWeight.w900,
                                      color: colors.ink),
                                ),
                                if (product.hasDiscount)
                                  Text(
                                    '\$${product.price.toStringAsFixed(2)}',
                                    style: AppText.body.copyWith(
                                        fontSize: 11,
                                        color: secondary,
                                        decoration: TextDecoration.lineThrough),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ))));
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;
  final VoidCallback onPressed;

  const _PhotoButton(
      {required this.icon,
      required this.label,
      required this.foreground,
      required this.background,
      required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      icon: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox.square(
            dimension: 32, child: Icon(icon, size: 19, color: foreground)),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const QuantityStepper(
      {super.key,
      required this.quantity,
      required this.onDecrement,
      required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.line)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          QuantityStepButton(
              icon: Icons.remove_rounded,
              onTap: onDecrement,
              enabled: quantity > 0),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 22),
            child: Text('$quantity',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: colors.ink)),
          ),
          QuantityStepButton(icon: Icons.add_rounded, onTap: onIncrement),
        ],
      ),
    );
  }
}

class QuantityStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const QuantityStepButton(
      {super.key,
      required this.icon,
      required this.onTap,
      this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip:
          icon == Icons.add_rounded ? 'Increase quantity' : 'Decrease quantity',
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      color: AppColors.of(context).ink,
      icon: Icon(icon, size: 18),
      onPressed: enabled ? onTap : null,
    );
  }
}
