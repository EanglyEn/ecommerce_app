import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/features/notification/model/notification.dart';
import 'package:ecommerce_app/features/notification/provider/notification_provider.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/order/provider/order_provider.dart';

final checkoutControllerProvider = Provider<CheckoutController>((ref) {
  return CheckoutController(ref);
});

class CheckoutController {
  final Ref _ref;

  const CheckoutController(this._ref);

  Order? placeOrder() {
    final cartItems = _ref.read(cartProvider);
    if (cartItems.isEmpty) return null;

    final total = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );

    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      status: OrderStatus.processing,
      items: cartItems
          .map(
            (item) => OrderItem(
              product: item.product,
              quantity: item.quantity,
            ),
          )
          .toList(),
      total: total,
    );

    _ref.read(orderProvider.notifier).addOrder(order);
    _ref.read(notificationProvider.notifier).addNotification(
          Notification(
            id: 'order-${order.id}',
            title: 'Order confirmed',
            message: 'Your order #${order.id} has been placed successfully.',
            time: 'Just now',
            type: NotificationType.order,
            isRead: false,
            dateGroup: 'Today',
            orderId: order.id,
          ),
        );
    _ref.read(cartProvider.notifier).clearCart();

    return order;
  }
}
