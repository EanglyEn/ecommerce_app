// ignore_for_file: deprecated_member_use

import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/core/widgets/motion.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_dialog.dart';
import 'package:ecommerce_app/core/widgets/app_empty_state.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/checkout/model/pricing.dart';
import 'package:ecommerce_app/core/router/app_router.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final quote = ref.watch(cartQuoteProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: cartItems.isEmpty
          ? AppEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message:
                  'Add some products to your cart and they will appear here.',
              buttonText: 'Start shopping',
              onButtonPressed: () => goShopping(context, ref),
            )
          : LayoutBuilder(builder: (context, box) {
              final side = ((box.maxWidth - 720) / 2).clamp(16.0, 2000.0);
              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  side,
                  8,
                  side,
                  160,
                ),
                children: [
                  // -------------------------------------------------------------
                  // CART HEADER
                  // -------------------------------------------------------------

                  _CartHeader(
                    itemCount: cartItems.length,
                  ),

                  const SizedBox(height: 14),

                  // -------------------------------------------------------------
                  // CART ITEMS
                  // -------------------------------------------------------------

                  ...cartItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey('cart-${item.key}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  color: Colors.white),
                              SizedBox(width: 6),
                              Text('Remove',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        onDismissed: (_) {
                          final product = item.product;
                          final quantity = item.quantity;
                          final controller = ref.read(cartControllerProvider);
                          controller.removeProduct(item.key);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(SnackBar(
                            content: Text('${product.name} removed'),
                            action: SnackBarAction(
                              label: 'Undo',
                              textColor: AppColors.brand,
                              onPressed: () => controller.addProduct(product,
                                  size: item.size,
                                  color: item.color,
                                  quantity: quantity),
                            ),
                          ));
                        },
                        child: _CartItemCard(
                          item: item,
                          onIncrement: () {
                            ref.read(cartControllerProvider).incrementQuantity(
                                  item.key,
                                );
                          },
                          onDecrement: () async {
                            // -----------------------------------------------------
                            // More than 1
                            // -----------------------------------------------------

                            if (item.quantity > 1) {
                              ref
                                  .read(cartControllerProvider)
                                  .decrementQuantity(
                                    item.key,
                                  );

                              return;
                            }

                            // -----------------------------------------------------
                            // Quantity == 1
                            // Ask before removing
                            // -----------------------------------------------------

                            final shouldRemove = await AppDialog.showConfirm(
                              context,
                              title: 'Remove item?',
                              message: 'This is the last item in your cart. '
                                  'Do you want to remove "${item.product.name}"?',
                              confirmText: 'Remove',
                              cancelText: 'Keep',
                              destructive: true,
                            );

                            if (!shouldRemove) return;

                            ref.read(cartControllerProvider).removeProduct(
                                  item.key,
                                );

                            if (!context.mounted) return;

                            AppSnackBar.success(
                              context,
                              'Item removed from your cart',
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const _PromoField(),
                  const SizedBox(height: 12),
                  _OrderSummary(quote: quote),
                ],
              );
            }),

      // =======================================================================
      // CHECKOUT BAR
      // =======================================================================

      bottomNavigationBar: cartItems.isEmpty
          ? null
          : Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 752),
                child: _CheckoutBar(
                  total: quote.total,
                  itemCount: cartItems.length,
                  onCheckout: () =>
                      Navigator.of(context).pushNamed(AppRoutes.payment),
                ),
              ),
            ),
    );
  }
}

class _PromoField extends ConsumerStatefulWidget {
  const _PromoField();

  @override
  ConsumerState<_PromoField> createState() => _PromoFieldState();
}

class _PromoFieldState extends ConsumerState<_PromoField> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final code = _controller.text.trim();
    if (code.isEmpty) return;
    final promo = StorePricing.find(code);
    if (promo == null) {
      setState(() => _error = 'That code isn\'t valid.');
      return;
    }
    final subtotal = ref.read(cartQuoteProvider).subtotal;
    if (subtotal < promo.minSubtotal) {
      setState(() => _error =
          '${promo.code} needs an order over \$${promo.minSubtotal.toStringAsFixed(0)}.');
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(appliedPromoProvider.notifier).state = promo;
    _controller.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final quote = ref.watch(cartQuoteProvider);
    final selected = ref.watch(appliedPromoProvider);

    if (selected != null) {
      final active = quote.promo != null;
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: BoxDecoration(
          color: (active ? AppColors.success : Colors.orange)
              .withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: (active ? AppColors.success : Colors.orange)
                  .withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            Icon(
                active ? Icons.local_offer_rounded : Icons.info_outline_rounded,
                size: 20,
                color: active ? AppColors.success : Colors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selected.code,
                      style: AppText.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4)),
                  Text(
                      active
                          ? selected.description
                          : 'Add \$${(selected.minSubtotal - quote.subtotal).toStringAsFixed(2)} more to use this code',
                      style: AppText.body
                          .copyWith(color: colors.muted, fontSize: 12.5)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove code',
              style: IconButton.styleFrom(backgroundColor: Colors.transparent),
              onPressed: () =>
                  ref.read(appliedPromoProvider.notifier).state = null,
              icon: Icon(Icons.close_rounded, color: colors.muted, size: 20),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _apply(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: 'Promo code',
                  prefixIcon: const Icon(Icons.local_offer_outlined),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                        color: _error == null ? colors.line : Colors.redAccent),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _apply,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.ink,
                  foregroundColor: colors.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 6),
            child: Text(_error!,
                style: AppText.body
                    .copyWith(color: Colors.redAccent, fontSize: 12.5)),
          ),
      ],
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final CartQuote quote;

  const _OrderSummary({required this.quote});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final savings = quote.productSavings;
    Widget row(String label, String value, {Color? color, bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: AppText.body.copyWith(
                      color: bold ? colors.ink : colors.muted,
                      fontSize: bold ? 15 : 13.5,
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
            ),
            Text(value,
                style: AppText.body.copyWith(
                    color: color ?? colors.ink,
                    fontSize: bold ? 17 : 13.5,
                    fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('Order summary',
                style: AppText.heading.copyWith(
                    color: colors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
          ),
          row('Subtotal', '\$${quote.listPrice.toStringAsFixed(2)}'),
          if (savings > 0.004)
            row('Sale savings', '-\$${savings.toStringAsFixed(2)}',
                color: AppColors.success),
          if (quote.promo != null && quote.promoDiscount > 0)
            row('Promo ${quote.promo!.code}',
                '-\$${quote.promoDiscount.toStringAsFixed(2)}',
                color: AppColors.success),
          row(
            'Shipping',
            quote.shipping == 0
                ? 'Free'
                : '\$${quote.shipping.toStringAsFixed(2)}',
            color: quote.shipping == 0 ? AppColors.success : null,
          ),
          if (quote.untilFreeShipping > 0) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 5,
                value: (1 -
                        quote.untilFreeShipping / StorePricing.freeShippingFrom)
                    .clamp(0.0, 1.0),
                backgroundColor: colors.line,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add \$${quote.untilFreeShipping.toStringAsFixed(2)} more for free shipping',
              style: AppText.body.copyWith(color: colors.muted, fontSize: 12.5),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Divider(height: 1, color: colors.line),
          ),
          row('Total', '\$${quote.total.toStringAsFixed(2)}', bold: true),
        ],
      ),
    );
  }
}

// =============================================================================
// CART HEADER
// =============================================================================

class _CartHeader extends StatelessWidget {
  final int itemCount;

  const _CartHeader({
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
          style: AppText.label.copyWith(
            color: AppColors.of(context).muted,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Text(
          'Adjust quantity below',
          style: AppText.label.copyWith(
            color: AppColors.of(context).muted,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// CART ITEM
// =============================================================================

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.of(context).line.withOpacity(0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===================================================================
          // PRODUCT IMAGE
          // ===================================================================

          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: 82,
              height: 82,
              color: AppColors.of(context).bg,
              child: Image.asset(
                product.imageAsset,
                frameBuilder: loadingImageFrame,
                fit: BoxFit.cover,
                cacheWidth: decodeWidth(context, 82),
                errorBuilder: (_, __, ___) {
                  return Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.of(context).muted,
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(width: 13),

          // ===================================================================
          // PRODUCT INFO
          // ===================================================================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category
                Text(
                  product.category.toUpperCase(),
                  style: AppText.label.copyWith(
                    color: AppColors.brand,
                    fontSize: 9.5,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                // Product name
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (item.options != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.options!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(
                      color: AppColors.of(context).muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],

                const SizedBox(height: 5),

                // Price
                Row(
                  children: [
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      style: AppText.body.copyWith(
                        color: AppColors.brand,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'each',
                      style: AppText.body.copyWith(
                        color: AppColors.of(context).muted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // Quantity + subtotal
                Row(
                  children: [
                    _QuantityControl(
                      quantity: item.quantity,
                      onDecrement: onDecrement,
                      onIncrement: onIncrement,
                    ),
                    const Spacer(),
                    Text(
                      '\$${(product.discountedPrice * item.quantity).toStringAsFixed(2)}',
                      style: AppText.heading.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// QUANTITY CONTROL
// =============================================================================

class _QuantityControl extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityControl({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.of(context).bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.of(context).line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniButton(
            icon: Icons.remove_rounded,
            onTap: onDecrement,
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _MiniButton(
            icon: Icons.add_rounded,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// MINI BUTTON
// =============================================================================

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 15,
            color: AppColors.brand,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHECKOUT BAR
// =============================================================================

class _CheckoutBar extends StatelessWidget {
  final double total;
  final int itemCount;
  final VoidCallback onCheckout;

  const _CheckoutBar({
    required this.total,
    required this.itemCount,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          20,
          14,
          20,
          16,
        ),
        decoration: BoxDecoration(
          color: AppColors.of(context).surface,
          border: Border(
            top: BorderSide(
              color: AppColors.of(context).line.withOpacity(0.7),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: AppText.label.copyWith(
                        color: AppColors.of(context).muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$itemCount '
                      '${itemCount == 1 ? 'item' : 'items'}',
                      style: AppText.body.copyWith(
                        color: AppColors.of(context).muted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: AppText.heading.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brand,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: onCheckout,
                icon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                ),
                label: const Text('Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
