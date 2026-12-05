import 'package:ecommerce_app/features/checkout/model/pricing.dart';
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

  Future<void> addProduct(
    Product product, {
    int quantity = 1,
    String? size,
    String? color,
  }) {
    if (quantity < 1) throw ArgumentError.value(quantity, 'quantity');
    final key = cartLineKey(product.id, size: size, color: color);
    return _edit((cart) {
      if (!cart.any((item) => item.key == key)) {
        return [
          ...cart,
          CartItem(
            product: product,
            quantity: quantity,
            size: size,
            color: color,
          ),
        ];
      }
      return _adjustQuantity(cart, key, quantity);
    });
  }

  List<CartItem> _adjustQuantity(List<CartItem> cart, String key, int delta) =>
      [
        for (final item in cart)
          if (item.key != key)
            item
          else if (item.quantity + delta > 0)
            item.copyWith(quantity: item.quantity + delta),
      ];

  Future<void> incrementQuantity(String key) =>
      _edit((cart) => _adjustQuantity(cart, key, 1));
  Future<void> decrementQuantity(String key) =>
      _edit((cart) => _adjustQuantity(cart, key, -1));
  Future<void> removeProduct(String key) =>
      _edit((cart) => cart.where((item) => item.key != key).toList());
}

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0.0, (sum, item) => sum + item.totalPrice);
});

final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.quantity);
});

final appliedPromoProvider = StateProvider<PromoCode?>((ref) => null);

final cartQuoteProvider = Provider<CartQuote>((ref) {
  return CartQuote.of(ref.watch(cartProvider), ref.watch(appliedPromoProvider));
});
