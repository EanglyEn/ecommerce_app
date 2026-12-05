import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderProvider = Provider<List<Order>>((ref) {
  final account = ref.watch(authProvider)?.email ?? '';
  return ref.watch(
          shoppingStoreProvider.select((data) => data.orders[account])) ??
      const [];
});

final orderControllerProvider = Provider<OrderController>(OrderController.new);

class OrderController {
  const OrderController(this._ref);

  final Ref _ref;

  Future<bool> cancel(String orderId) async {
    final account = _ref.read(authProvider)?.email;
    if (account == null) return false;
    var changed = false;
    await _ref.read(shoppingStoreProvider.notifier).update((data) {
      final orders = data.orders[account];
      bool cancellable(Order order) =>
          order.id == orderId && order.status == OrderStatus.processing;
      if (orders == null || !orders.any(cancellable)) return data;
      changed = true;
      return data.copyWith(orders: {
        ...data.orders,
        account: [
          for (final order in orders)
            cancellable(order)
                ? order.withStatus(OrderStatus.cancelled)
                : order,
        ],
      });
    });
    return changed;
  }

  Future<void> buyAgain(Order order) async {
    final catalog = {
      for (final product in _ref.read(productListProvider)) product.id: product,
    };
    final cart = _ref.read(cartControllerProvider);
    for (final item in order.items) {
      await cart.addProduct(
        catalog[item.product.id] ?? item.product,
        quantity: item.quantity,
        size: item.size,
        color: item.color,
      );
    }
  }
}
