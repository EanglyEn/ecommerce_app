import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/home/ui/home_screen.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_catalog.dart';

void main() {
  final products = TestProductSource.products;

  test('price sorts use the discounted price', () {
    final asc =
        const ProductFilters(sort: ProductSort.priceLowHigh).apply(products);
    final desc =
        const ProductFilters(sort: ProductSort.priceHighLow).apply(products);
    for (var i = 1; i < asc.length; i++) {
      expect(asc[i - 1].discountedPrice <= asc[i].discountedPrice, isTrue);
      expect(desc[i - 1].discountedPrice >= desc[i].discountedPrice, isTrue);
    }
    expect(asc.length, products.length);
  });

  test('filters narrow by price, rating and sale', () {
    final result = const ProductFilters(
      minPrice: 20,
      maxPrice: 60,
      minRating: 4.5,
      onSaleOnly: true,
    ).apply(products);
    expect(result, isNotEmpty);
    for (final p in result) {
      expect(p.discountedPrice, inInclusiveRange(20, 60));
      expect(p.rating, greaterThanOrEqualTo(4.5));
      expect(p.hasDiscount, isTrue);
    }
    expect(
        const ProductFilters(minRating: 4.5, onSaleOnly: true).activeCount, 2);
  });

  testWidgets('sort sheet reorders the home grid and clear filters resets it',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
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
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byTooltip('Sort and filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high'));
    await tester.pump();
    await tester.tap(find.text('On sale only'));
    await tester.pump();
    await tester.tap(find.textContaining(RegExp(r'^Show \d+ product')));
    await tester.pumpAndSettle();

    final shown = container.read(filteredProductListProvider);
    expect(shown.every((p) => p.hasDiscount), isTrue);
    expect(shown.first.discountedPrice,
        shown.map((p) => p.discountedPrice).reduce((a, b) => a < b ? a : b));
    expect(container.read(productFiltersProvider).activeCount, 2);

    container.read(productFiltersProvider.notifier).state =
        const ProductFilters(minPrice: 100000);
    await tester.pump();
    expect(find.text('No products found'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(container.read(productFiltersProvider).activeCount, 0);
    expect(container.read(filteredProductListProvider), hasLength(23));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
