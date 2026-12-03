// ignore_for_file: deprecated_member_use

import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/app/main_shell.dart';
import 'package:ecommerce_app/app/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_dialog.dart';
import 'package:ecommerce_app/core/widgets/app_empty_state.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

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
                        key: ValueKey('cart-${item.product.id}'),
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
                          controller.removeProduct(product.id);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(SnackBar(
                            content: Text('${product.name} removed'),
                            action: SnackBarAction(
                              label: 'Undo',
                              textColor: AppColors.brand,
                              onPressed: () => controller.addProduct(product,
                                  quantity: quantity),
                            ),
                          ));
                        },
                        child: _CartItemCard(
                          item: item,
                          onIncrement: () {
                            ref.read(cartControllerProvider).incrementQuantity(
                                  item.product.id,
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
                                    item.product.id,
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
                                  item.product.id,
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
                  _OrderSummary(
                    subtotal: cartItems.fold(
                        0.0, (sum, i) => sum + i.product.price * i.quantity),
                    total: total,
                  ),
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
                  total: total,
                  itemCount: cartItems.length,
                  onCheckout: () {
                    _checkout(
                      context,
                      ref,
                      total,
                    );
                  },
                ),
              ),
            ),
    );
  }

  // ===========================================================================
  // CHECKOUT
  // ===========================================================================

  Future<void> _checkout(
    BuildContext context,
    WidgetRef ref,
    double total,
  ) async {
    final shouldCheckout = await AppDialog.showConfirm(
      context,
      title: 'Continue to demo checkout?',
      message: 'Your total is \$${total.toStringAsFixed(2)}. '
          'You can save a simulated order on this device.',
      confirmText: 'Continue',
      cancelText: 'Cancel',
    );

    if (!shouldCheckout) return;

    if (!context.mounted) return;
    Navigator.of(context).pushNamed('/payment');
  }
}

class _OrderSummary extends StatelessWidget {
  final double subtotal;
  final double total;

  const _OrderSummary({required this.subtotal, required this.total});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final savings = subtotal - total;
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
          row('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          if (savings > 0.004)
            row('You save', '-\$${savings.toStringAsFixed(2)}',
                color: AppColors.success),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Divider(height: 1, color: colors.line),
          ),
          row('Total', '\$${total.toStringAsFixed(2)}', bold: true),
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
  final dynamic item;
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
                fit: BoxFit.cover,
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
