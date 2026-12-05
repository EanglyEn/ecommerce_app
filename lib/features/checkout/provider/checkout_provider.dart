import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/checkout/model/pricing.dart';
import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/notification/model/notification.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/payment/model/payment_method.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkoutControllerProvider =
    Provider<CheckoutController>(CheckoutController.new);

class CheckoutController {
  final Ref _ref;

  const CheckoutController(this._ref);

  Future<Order?> placeOrder(PaymentMethod method) async {
    final account = _ref.read(authProvider)?.email;
    if (account == null) throw StateError('Sign in to save a demo order.');
    Order? saved;
    await _ref.read(shoppingStoreProvider.notifier).update((data) {
      if (data.cart.isEmpty || _ref.read(authProvider)?.email != account) {
        return data;
      }
      final now = DateTime.now();
      final quote = CartQuote.of(data.cart, _ref.read(appliedPromoProvider));
      final order = Order(
        id: 'DEMO-${now.microsecondsSinceEpoch}',
        date: now,
        status: OrderStatus.processing,
        items: [
          for (final item in data.cart)
            OrderItem(
                product: item.product,
                quantity: item.quantity,
                size: item.size,
                color: item.color)
        ],
        total: quote.total,
        paymentMethod: method,
        subtotal: quote.subtotal,
        discount: quote.promoDiscount,
        shipping: quote.shipping,
        promoCode: quote.promo?.code,
      );
      saved = order;
      final notice = Notification(
        id: 'order-${order.id}',
        title: 'Demo order saved',
        message: 'Order #${order.id} was saved on this device.',
        time: 'Just now',
        type: NotificationType.order,
        isRead: false,
        dateGroup: 'Today',
        orderId: order.id,
      );
      return data.copyWith(
        cart: const [],
        orders: {
          ...data.orders,
          account: [order, ...?data.orders[account]]
        },
        notifications: {
          ...data.notifications,
          account: [notice, ...?data.notifications[account]]
        },
      );
    });
    if (saved != null) _ref.read(appliedPromoProvider.notifier).state = null;
    return saved;
  }
}
