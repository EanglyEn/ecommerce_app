import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/checkout/provider/checkout_provider.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/order/provider/order_provider.dart';
import 'package:ecommerce_app/features/payment/model/payment_method.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:ecommerce_app/features/product/provider/recently_viewed_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_catalog.dart';

Future<ProviderContainer> _container() async {
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [
    preferencesProvider.overrideWithValue(prefs),
    testCatalogOverride,
  ]);
  addTearDown(container.dispose);
  await container.read(catalogProvider.future);
  return container;
}

void main() {
  final products = TestProductSource.products;

  test('recently viewed keeps newest first, without duplicates, and persists',
      () async {
    SharedPreferences.setMockInitialValues({});
    final container = await _container();
    final notifier = container.read(recentlyViewedIdsProvider.notifier);
    for (final product in products) {
      notifier.add(product.id);
    }
    notifier.add(products.first.id);

    final ids = container.read(recentlyViewedIdsProvider);
    expect(ids.first, products.first.id);
    expect(ids.length, RecentlyViewedNotifier.limit);
    expect(ids.toSet().length, ids.length);
    expect(container.read(recentlyViewedProvider).first.id, products.first.id);

    final reopened = await _container();
    expect(reopened.read(recentlyViewedIdsProvider), ids);
  });

  test('related products share the category and exclude the product', () async {
    SharedPreferences.setMockInitialValues({});
    final container = await _container();
    final shoe = products.firstWhere((p) => p.category == 'Footwear');
    final related = container.read(relatedProductsProvider(shoe.id));
    expect(related, isNotEmpty);
    expect(related.every((p) => p.category == shoe.category), isTrue);
    expect(related.any((p) => p.id == shoe.id), isFalse);
    for (var i = 1; i < related.length; i++) {
      expect(related[i - 1].rating >= related[i].rating, isTrue);
    }
  });

  test('orders can be cancelled once and bought again with their options',
      () async {
    SharedPreferences.setMockInitialValues({});
    final container = await _container();
    await container.read(authProvider.notifier).register(
          name: 'Shopper',
          email: 'shopper@example.com',
          password: 'demo-password',
        );
    final shoe = products.firstWhere((p) => p.sizes.isNotEmpty);
    await container
        .read(cartControllerProvider)
        .addProduct(shoe, quantity: 2, size: '42');
    final order = await container
        .read(checkoutControllerProvider)
        .placeOrder(PaymentMethod.cashOnDelivery);
    expect(order, isNotNull);
    expect(container.read(cartProvider), isEmpty);

    final controller = container.read(orderControllerProvider);
    expect(await controller.cancel(order!.id), isTrue);
    expect(container.read(orderProvider).single.status, OrderStatus.cancelled);
    expect(await controller.cancel(order.id), isFalse);

    await controller.buyAgain(container.read(orderProvider).single);
    final line = container.read(cartProvider).single;
    expect(line.product.id, shoe.id);
    expect(line.size, '42');
    expect(line.quantity, 2);
  });
}
