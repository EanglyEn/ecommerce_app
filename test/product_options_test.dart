import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/ui/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_catalog.dart';

void main() {
  final shoe = TestProductSource.products.firstWhere((p) => p.sizes.isNotEmpty);
  final plain = TestProductSource.products.firstWhere((p) => !p.hasOptions);

  test('catalog options survive a JSON round trip', () {
    expect(shoe.sizes, contains('42'));
    final copy = Product.fromJson(shoe.toJson());
    expect(copy.sizes, shoe.sizes);
    expect(copy.colors.map((c) => c.name), shoe.colors.map((c) => c.name));
    expect(copy.colors.map((c) => c.value), shoe.colors.map((c) => c.value));
  });

  test('older saved cart lines without options keep working', () {
    final item = CartItem.fromJson({
      'product': plain.toJson(),
      'quantity': 2,
    });
    expect(item.key, plain.id);
    expect(item.options, isNull);
  });

  test('each size and colour is its own cart line', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride,
    ]);
    addTearDown(container.dispose);
    final cart = container.read(cartControllerProvider);
    final color = shoe.colors.isEmpty ? null : shoe.colors.first.name;

    await cart.addProduct(shoe, size: '41', color: color);
    await cart.addProduct(shoe, size: '42', color: color);
    await cart.addProduct(shoe, size: '42', color: color);
    await cart.addProduct(plain);

    final items = container.read(cartProvider);
    expect(items, hasLength(3));
    final size42 = items.firstWhere((i) => i.size == '42');
    expect(size42.quantity, 2);
    expect(size42.options, contains('Size 42'));

    await cart.decrementQuantity(size42.key);
    await cart.removeProduct(cartLineKey(shoe.id, size: '41', color: color));
    final left = container.read(cartProvider);
    expect(left, hasLength(2));
    expect(left.firstWhere((i) => i.size == '42').quantity, 1);
  });

  testWidgets('product page asks for a size before adding to cart',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride,
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: ProductDetailScreen(product: shoe)),
    ));

    expect(find.text('Select a size'), findsOneWidget);
    await tester.tap(find.text('Select a size'));
    await tester.pump();
    expect(container.read(cartProvider), isEmpty);
    expect(find.text('Please choose a size'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, '42'));
    await tester.pump();
    await tester.tap(find.text('Add to Cart'));
    await tester.pump();

    final line = container.read(cartProvider).single;
    expect(line.size, '42');
    expect(line.color, shoe.colors.isEmpty ? null : shoe.colors.first.name);
    expect(find.text('View cart (1)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
