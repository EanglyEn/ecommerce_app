import 'package:ecommerce_app/app/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_dialog.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/ui/product_card.dart'
    show QuantityStepper;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'product_card.dart' show QuantityStepper, QuantityStepButton;

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final product = widget.product;
    final quantity = ref.watch(cartProvider.select((items) {
      for (final item in items) {
        if (item.product.id == product.id) return item.quantity;
      }
      return 0;
    }));
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1024;
    final info = _ProductInfo(
      product: product,
      quantity: quantity,
      onDecrement: () => _decreaseQuantity(quantity),
      onIncrement: () => _increaseQuantity(quantity),
      desktop: desktop,
    );
    final cartButton = _CartButton(
      product: product,
      quantity: quantity,
      onAdd: () => _increaseQuantity(0),
    );

    return Scaffold(
      backgroundColor: colors.surface,
      body: desktop
          ? SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 22, 32, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BackButton(),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: AspectRatio(
                                  aspectRatio: 1.15,
                                  child: _ProductImage(product: product),
                                ),
                              ),
                            ),
                            const SizedBox(width: 40),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  info,
                                  const SizedBox(height: 24),
                                  cartButton,
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: colors.surface,
                  surfaceTintColor: Colors.transparent,
                  pinned: true,
                  expandedHeight: (width * .93).clamp(240.0, 420.0).toDouble(),
                  leading: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Material(
                      color: colors.surface,
                      shape: const CircleBorder(),
                      elevation: 3,
                      shadowColor: Colors.black.withValues(alpha: 0.25),
                      child: const BackButton(),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        _ProductImage(product: product),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -1,
                          child: Container(
                            height: 30,
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(30)),
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: colors.line,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  sliver: SliverToBoxAdapter(child: info),
                ),
              ],
            ),
      bottomNavigationBar: desktop
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                  child: Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quantity > 1 ? 'Total' : 'Price',
                            style: AppText.label
                                .copyWith(color: colors.muted, fontSize: 12),
                          ),
                          Text(
                            '\$${(product.discountedPrice * (quantity == 0 ? 1 : quantity)).toStringAsFixed(2)}',
                            style: AppText.body.copyWith(
                                color: colors.ink,
                                fontSize: 21,
                                height: 1.15,
                                fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                      const SizedBox(width: 18),
                      Expanded(child: cartButton),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  void _increaseQuantity(int currentQuantity) {
    final product = widget.product;
    if (currentQuantity == 0) {
      ref.read(cartControllerProvider).addProduct(product);
      AppSnackBar.success(context, '${product.name} added to cart');
      return;
    }
    ref.read(cartControllerProvider).incrementQuantity(product.id);
  }

  Future<void> _decreaseQuantity(int currentQuantity) async {
    if (currentQuantity <= 0) return;
    if (currentQuantity > 1) {
      ref.read(cartControllerProvider).decrementQuantity(widget.product.id);
      return;
    }
    final shouldRemove = await AppDialog.showConfirm(
      context,
      title: 'Remove item?',
      message:
          'This is the last item in your cart. Do you want to remove "${widget.product.name}"?',
      confirmText: 'Remove',
      cancelText: 'Keep',
    );
    if (!shouldRemove || !mounted) return;
    ref.read(cartControllerProvider).removeProduct(widget.product.id);
    AppSnackBar.success(context, 'Item removed from your cart');
  }
}

class _ProductImage extends StatelessWidget {
  final Product product;

  const _ProductImage({required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Hero(
      tag: 'product-image-${product.id}',
      child: Image.asset(
        product.imageAsset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => ColoredBox(
          color: colors.bg,
          child: Icon(Icons.image_outlined, size: 48, color: colors.muted),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd;

  const _CartButton(
      {required this.product, required this.quantity, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return FilledButton.icon(
      onPressed: quantity == 0 ? onAdd : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: AppColors.brandDark,
        foregroundColor: Colors.white,
        disabledBackgroundColor: colors.bg,
        disabledForegroundColor: colors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle:
            AppText.body.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      icon: Icon(
          quantity == 0 ? Icons.shopping_bag_outlined : Icons.check_rounded,
          size: 20),
      label: Text(quantity == 0 ? 'Add to Cart' : 'In Cart ($quantity)'),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool desktop;

  const _ProductInfo({
    required this.product,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final secondary =
        Color.alphaBlend(colors.ink.withValues(alpha: 0.70), colors.surface);
    final sectionHeading = AppText.body
        .copyWith(fontSize: 16, color: colors.ink, fontWeight: FontWeight.w800);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                product.category,
                style: AppText.label.copyWith(fontSize: 14, color: secondary),
              ),
            ),
            Semantics(
              label: 'Rating ${product.rating} out of 5',
              excludeSemantics: true,
              child: Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 18, color: Color(0xFFE09909)),
                  const SizedBox(width: 3),
                  Text('${product.rating}', style: sectionHeading),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            product.name,
            style: AppText.body.copyWith(
                color: colors.ink,
                fontSize: desktop ? 40 : 32,
                height: 1.08,
                letterSpacing: -1.1,
                fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '\$${product.discountedPrice.toStringAsFixed(2)}',
              style: AppText.body.copyWith(
                  color: colors.ink,
                  fontSize: 27,
                  height: 1.18,
                  fontWeight: FontWeight.w900),
            ),
            if (product.hasDiscount) ...[
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: AppText.body.copyWith(
                    color: secondary,
                    fontSize: 16,
                    decoration: TextDecoration.lineThrough),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.brandDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  child: Text(
                    'Save ${product.discountPercent}%',
                    style: AppText.label
                        .copyWith(color: Colors.white, fontSize: 12.5),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(
                child: _Perk(
                    icon: Icons.local_shipping_outlined,
                    title: 'Fast delivery',
                    subtitle: '2–4 days')),
            SizedBox(width: 8),
            Expanded(
                child: _Perk(
                    icon: Icons.autorenew_rounded,
                    title: 'Easy returns',
                    subtitle: '30 days')),
            SizedBox(width: 8),
            Expanded(
                child: _Perk(
                    icon: Icons.verified_user_outlined,
                    title: 'Secure pay',
                    subtitle: 'Protected')),
          ],
        ),
        const SizedBox(height: 23),
        Divider(height: 1, color: colors.line),
        const SizedBox(height: 20),
        Text('Product details', style: sectionHeading),
        const SizedBox(height: 6),
        Text(
          product.description,
          style: AppText.body
              .copyWith(fontSize: 15, color: secondary, height: 1.55),
        ),
        const SizedBox(height: 20),
        Divider(height: 1, color: colors.line),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Text('Quantity', style: sectionHeading),
              QuantityStepper(
                  quantity: quantity,
                  onDecrement: onDecrement,
                  onIncrement: onIncrement),
            ],
          ),
        ),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Perk(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.brand),
          const SizedBox(height: 6),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body.copyWith(
                  color: colors.ink,
                  fontSize: 12.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800)),
          Text(subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body
                  .copyWith(color: colors.muted, fontSize: 11.5, height: 1.3)),
        ],
      ),
    );
  }
}
