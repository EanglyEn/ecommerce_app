import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/features/product/provider/recently_viewed_provider.dart';
import 'package:ecommerce_app/features/product/ui/product_shelf.dart';
import 'package:ecommerce_app/core/widgets/app_dialog.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/ui/product_card.dart'
    show QuantityStepper;
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/core/widgets/discount_badge.dart';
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
  String? _size;
  String? _color;
  bool _showSizeError = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product.colors.isNotEmpty) _color = product.colors.first.name;
    if (product.sizes.length == 1) _size = product.sizes.single;
    Future.microtask(() {
      if (mounted) {
        ref.read(recentlyViewedIdsProvider.notifier).add(product.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final product = widget.product;
    final key = _lineKey;
    final related = ref.watch(relatedProductsProvider(product.id));
    final quantity = ref.watch(cartProvider.select((items) {
      for (final item in items) {
        if (item.key == key) return item.quantity;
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
      options: product.hasOptions
          ? _OptionPickers(
              product: product,
              size: _size,
              color: _color,
              showSizeError: _showSizeError,
              onSize: (value) => setState(() {
                _size = value;
                _showSizeError = false;
              }),
              onColor: (value) => setState(() => _color = value),
            )
          : null,
    );
    final cartButton = _CartButton(
      product: product,
      quantity: quantity,
      needsSize: _needsSize,
      onAdd: () => _increaseQuantity(0),
      onViewCart: () {
        ref.read(shellTabProvider.notifier).state = 2;
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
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
                        if (related.isNotEmpty) ...[
                          const SizedBox(height: 40),
                          ProductShelf(
                              title: 'You may also like', products: related),
                        ],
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
                if (related.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 28),
                    sliver: SliverToBoxAdapter(
                      child: ProductShelf(
                        title: 'You may also like',
                        products: related,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                    ),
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

  String get _lineKey =>
      cartLineKey(widget.product.id, size: _size, color: _color);

  bool get _needsSize => widget.product.sizes.isNotEmpty && _size == null;

  void _increaseQuantity(int currentQuantity) {
    final product = widget.product;
    if (_needsSize) {
      setState(() => _showSizeError = true);
      AppSnackBar.error(context, 'Please choose a size first');
      return;
    }
    if (currentQuantity == 0) {
      ref
          .read(cartControllerProvider)
          .addProduct(product, size: _size, color: _color);
      final options = optionsLabel(size: _size, color: _color);
      AppSnackBar.success(
          context,
          options == null
              ? '${product.name} added to cart'
              : '${product.name} ($options) added to cart');
      return;
    }
    ref.read(cartControllerProvider).incrementQuantity(_lineKey);
  }

  Future<void> _decreaseQuantity(int currentQuantity) async {
    if (currentQuantity <= 0) return;
    final key = _lineKey;
    if (currentQuantity > 1) {
      ref.read(cartControllerProvider).decrementQuantity(key);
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
    ref.read(cartControllerProvider).removeProduct(key);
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
        frameBuilder: loadingImageFrame,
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
  final bool needsSize;
  final VoidCallback onAdd;
  final VoidCallback? onViewCart;

  const _CartButton({
    required this.product,
    required this.quantity,
    required this.onAdd,
    this.needsSize = false,
    this.onViewCart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return FilledButton.icon(
      onPressed: quantity == 0 ? onAdd : onViewCart,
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
          quantity == 0
              ? Icons.shopping_bag_outlined
              : Icons.arrow_forward_rounded,
          size: 20),
      label: Text(quantity > 0
          ? 'View cart ($quantity)'
          : needsSize
              ? 'Select a size'
              : 'Add to Cart'),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool desktop;
  final Widget? options;

  const _ProductInfo({
    required this.product,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    required this.desktop,
    this.options,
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
              DiscountBadge.save(percent: product.discountPercent),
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
        if (options != null) ...[
          const SizedBox(height: 22),
          options!,
        ],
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

class _OptionPickers extends StatelessWidget {
  final Product product;
  final String? size;
  final String? color;
  final bool showSizeError;
  final ValueChanged<String> onSize;
  final ValueChanged<String> onColor;

  const _OptionPickers({
    required this.product,
    required this.size,
    required this.color,
    required this.showSizeError,
    required this.onSize,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final heading = AppText.body
        .copyWith(fontSize: 15, color: colors.ink, fontWeight: FontWeight.w800);
    final value = AppText.body.copyWith(
        fontSize: 14, color: colors.muted, fontWeight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.colors.isNotEmpty) ...[
          Text.rich(TextSpan(children: [
            TextSpan(text: 'Color  ', style: heading),
            TextSpan(text: color ?? '', style: value),
          ])),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final option in product.colors)
                _Swatch(
                  option: option,
                  selected: option.name == color,
                  onTap: () => onColor(option.name),
                ),
            ],
          ),
        ],
        if (product.colors.isNotEmpty && product.sizes.isNotEmpty)
          const SizedBox(height: 20),
        if (product.sizes.isNotEmpty) ...[
          Row(
            children: [
              Text('Size', style: heading),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: showSizeError
                      ? Text('Please choose a size',
                          key: const ValueKey('error'),
                          style: AppText.body.copyWith(
                              fontSize: 13,
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w700))
                      : Text(size == null ? 'EU' : 'EU $size',
                          key: const ValueKey('value'), style: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in product.sizes)
                _SizeChip(
                  label: option,
                  selected: option == size,
                  error: showSizeError,
                  onTap: () => onSize(option),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final ProductColor option;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fill = Color(option.value);
    final light = fill.computeLuminance() > 0.6;
    return Semantics(
      button: true,
      selected: selected,
      label: option.name,
      child: Tooltip(
        message: option.name,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.brand : Colors.transparent,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(color: colors.line),
              ),
              child: selected
                  ? Icon(Icons.check_rounded,
                      size: 18, color: light ? Colors.black87 : Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool error;
  final VoidCallback onTap;

  const _SizeChip({
    required this.label,
    required this.selected,
    required this.error,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Size $label',
      child: Material(
        color: selected ? AppColors.brandDark : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? AppColors.brandDark
                : error
                    ? Colors.redAccent
                    : colors.line,
            width: error && !selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 56,
            height: 46,
            child: Center(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : colors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
