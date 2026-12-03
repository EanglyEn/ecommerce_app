import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/cart/ui/cart_screen.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('swiping a cart item removes it and undo restores the quantity',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
        overrides: [preferencesProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    final product = container.read(productListProvider).first;
    await container
        .read(cartControllerProvider)
        .addProduct(product, quantity: 3);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CartScreen()),
    ));
    await tester.pumpAndSettle();

    await tester.fling(find.byKey(ValueKey('cart-${product.id}')),
        const Offset(-500, 0), 1500);
    await tester.pumpAndSettle();
    expect(container.read(cartProvider), isEmpty);
    expect(find.text('${product.name} removed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final items = container.read(cartProvider);
    expect(items, hasLength(1));
    expect(items.single.quantity, 3);
  });
}
