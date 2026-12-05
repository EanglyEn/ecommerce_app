import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_back_button.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/core/widgets/motion.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/widgets/app_dialog.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/order/provider/order_provider.dart';

class OrderDetailScreen extends ConsumerWidget {
  final Order order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

  Future<void> _buyAgain(
      BuildContext context, WidgetRef ref, Order order) async {
    await ref.read(orderControllerProvider).buyAgain(order);
    if (!context.mounted) return;
    ref.read(shellTabProvider.notifier).state = 2;
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppSnackBar.success(context, 'Items added to your cart');
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, Order order) async {
    final confirmed = await AppDialog.showConfirm(
      context,
      title: 'Cancel this order?',
      message: 'Order #${order.id} will be marked as cancelled.',
      confirmText: 'Cancel order',
      cancelText: 'Keep order',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final cancelled = await ref.read(orderControllerProvider).cancel(order.id);
    if (!context.mounted) return;
    if (cancelled) {
      AppSnackBar.success(context, 'Order cancelled');
    } else {
      AppSnackBar.error(context, 'This order can no longer be cancelled');
    }
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return const Color(0xFF2878E8);
      case OrderStatus.shipped:
        return const Color(0xFF8E4BD8);
      case OrderStatus.delivered:
        return const Color(0xFF2CB673);
      case OrderStatus.cancelled:
        return const Color(0xFFE05A5A);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final order = ref.watch(orderProvider.select((orders) {
      for (final saved in orders) {
        if (saved.id == this.order.id) return saved;
      }
      return this.order;
    }));
    final statusColor = _statusColor(order.status);
    final canCancel = order.status == OrderStatus.processing;

    return Scaffold(
      backgroundColor: colors.bg,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (canCancel) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _cancel(context, ref, order),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        child: const Text('Cancel order'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _buyAgain(context, ref, order),
                      icon: const Icon(Icons.replay_rounded, size: 20),
                      label: const Text('Buy again'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ===============================================================
            // APP BAR
            // ===============================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Demo order details',
                          style: AppText.heading.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '#${order.id}',
                          style: AppText.label.copyWith(
                            color: colors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SmallStatusBadge(
                    label: 'Demo',
                    color: statusColor,
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  // =========================================================
                  // STATUS HERO
                  // =========================================================
                  _StatusHero(
                    status: order.status,
                    color: statusColor,
                    title: 'Saved on this device',
                    description:
                        'Simulated order. No payment or delivery is scheduled.',
                    date: order.date,
                  ),

                  const SizedBox(height: 22),

                  // =========================================================
                  // ORDER ITEMS HEADER
                  // =========================================================
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order items',
                          style: AppText.heading.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}',
                        style: AppText.label.copyWith(
                          color: colors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // =========================================================
                  // ITEMS
                  // =========================================================
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _OrderItemCard(
                        item: item,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // =========================================================
                  // PRICE SUMMARY
                  // =========================================================
                  _PriceSummary(
                    order: order,
                  ),

                  const SizedBox(height: 14),

                  // =========================================================
                  // ORDER INFORMATION
                  // =========================================================
                  _OrderInformation(
                    order: order,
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
// STATUS HERO
// =============================================================================

class _StatusHero extends StatelessWidget {
  final OrderStatus status;
  final Color color;
  final String title;
  final String description;
  final DateTime date;

  const _StatusHero({
    required this.status,
    required this.color,
    required this.title,
    required this.description,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isCancelled = status == OrderStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.line.withOpacity(.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color.withOpacity(.11),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCancelled
                  ? Icons.close_rounded
                  : status == OrderStatus.delivered
                      ? Icons.check_rounded
                      : Icons.local_shipping_rounded,
              color: color,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.heading.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: AppText.body.copyWith(
                    fontSize: 12,
                    height: 1.45,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: colors.muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatDate(date),
                      style: AppText.label.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// =============================================================================
// SMALL STATUS BADGE
// =============================================================================

class _SmallStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _SmallStatusBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.label.copyWith(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// ORDER ITEM CARD
// =============================================================================

class _OrderItemCard extends StatelessWidget {
  final dynamic item;

  const _OrderItemCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final total = item.product.discountedPrice * item.quantity;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.line.withOpacity(.55),
        ),
      ),
      child: Row(
        children: [
          // Product image
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              item.product.imageAsset,
              frameBuilder: loadingImageFrame,
              fit: BoxFit.cover,
              cacheWidth: decodeWidth(context, 68),
              errorBuilder: (_, __, ___) {
                return Icon(
                  Icons.image_not_supported_outlined,
                  color: colors.muted,
                  size: 20,
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          // Product information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (item.options != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.options!,
                    style: AppText.body.copyWith(
                      fontSize: 11.5,
                      color: colors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.bg,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        'Qty ${item.quantity}',
                        style: AppText.label.copyWith(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: colors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '\$${item.product.discountedPrice.toStringAsFixed(2)}',
                      style: AppText.label.copyWith(
                        fontSize: 10,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Total
          Text(
            '\$${total.toStringAsFixed(2)}',
            style: AppText.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PRICE SUMMARY
// =============================================================================

class _PriceSummary extends StatelessWidget {
  final Order order;

  const _PriceSummary({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.line.withOpacity(.55),
        ),
      ),
      child: Column(
        children: [
          _PriceRow(
            label: 'Subtotal',
            value: '\$${(order.subtotal ?? order.total).toStringAsFixed(2)}',
          ),
          if (order.discount > 0) ...[
            const SizedBox(height: 11),
            _PriceRow(
              label: order.promoCode == null
                  ? 'Discount'
                  : 'Promo ${order.promoCode}',
              value: '-\$${order.discount.toStringAsFixed(2)}',
              valueColor: const Color(0xFF2CB673),
            ),
          ],
          const SizedBox(height: 11),
          _PriceRow(
            label: 'Shipping',
            value: order.shipping == 0
                ? 'Free'
                : '\$${order.shipping.toStringAsFixed(2)}',
            valueColor: order.shipping == 0 ? const Color(0xFF2CB673) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: colors.line.withOpacity(.55),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: AppText.body.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '\$${order.total.toStringAsFixed(2)}',
                style: AppText.heading.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PRICE ROW
// =============================================================================

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppText.label.copyWith(
              color: colors.muted,
              fontSize: 11,
            ),
          ),
        ),
        Text(
          value,
          style: AppText.body.copyWith(
            color: valueColor ?? colors.ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// ORDER INFORMATION
// =============================================================================

class _OrderInformation extends StatelessWidget {
  final Order order;

  const _OrderInformation({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.line.withOpacity(.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order information',
            style: AppText.heading.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.receipt_long_outlined,
            label: 'Order ID',
            value: '#${order.id}',
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Order date',
            value: _formatDate(order.date),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.inventory_2_outlined,
            label: 'Items',
            value: '${order.items.length}',
          ),
          const SizedBox(height: 12),
          if (order.paymentMethod != null) ...[
            _InfoRow(
              icon: Icons.wallet_outlined,
              label: 'Simulated method',
              value: order.paymentMethod!.label,
            ),
            const SizedBox(height: 12),
          ],
          _InfoRow(
            icon: Icons.payments_outlined,
            label: 'Order total',
            value: '\$${order.total.toStringAsFixed(2)}',
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// =============================================================================
// INFO ROW
// =============================================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 16,
            color: colors.muted,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppText.label.copyWith(
              color: colors.muted,
              fontSize: 10.5,
            ),
          ),
        ),
        Text(
          value,
          style: AppText.body.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
