import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartProvider = Provider<List<CartItem>>(
  (ref) => ref.watch(shoppingStoreProvider.select((data) => data.cart)),
);

final cartControllerProvider = Provider<CartController>(
  (ref) => CartController(ref.watch(shoppingStoreProvider.notifier)),
);

class CartController {
  final ShoppingStore _store;

  const CartController(this._store);

  Future<void> _edit(List<CartItem> Function(List<CartItem>) change) =>
      _store.update((data) => data.copyWith(cart: change(data.cart)));

  Future<void> addProduct(Product product, {int quantity = 1}) {
    if (quantity < 1) throw ArgumentError.value(quantity, 'quantity');
    return _edit((cart) {
      if (!cart.any((item) => item.product.id == product.id)) {
        return [...cart, CartItem(product: product, quantity: quantity)];
      }
      return _adjustQuantity(cart, product.id, quantity);
    });
  }

  List<CartItem> _adjustQuantity(List<CartItem> cart, String id, int delta) => [
        for (final item in cart)
          if (item.product.id != id)
            item
          else if (item.quantity + delta > 0)
            item.copyWith(quantity: item.quantity + delta),
      ];

  Future<void> incrementQuantity(String id) =>
      _edit((cart) => _adjustQuantity(cart, id, 1));
  Future<void> decrementQuantity(String id) =>
      _edit((cart) => _adjustQuantity(cart, id, -1));
  Future<void> removeProduct(String id) =>
      _edit((cart) => cart.where((item) => item.product.id != id).toList());
}

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0.0, (sum, item) => sum + item.totalPrice);
});

final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.quantity);
});
