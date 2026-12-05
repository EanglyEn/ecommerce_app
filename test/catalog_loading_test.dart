import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/home/ui/home_screen.dart';
import 'package:ecommerce_app/features/product/data/product_source.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_catalog.dart';

class _FlakySource implements ProductSource {
  int calls = 0;

  @override
  Future<List<Product>> fetchProducts() {
    calls++;
    if (calls == 1) return Future.error(Exception('offline'));
    return Future.value(TestProductSource.products);
  }
}

void main() {
  testWidgets('home shows an error with retry when products fail to load',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final source = _FlakySource();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        productSourceProvider.overrideWithValue(source),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text("Couldn't load products"), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();

    expect(source.calls, 2);
    expect(find.text("Couldn't load products"), findsNothing);
    expect(find.text(TestProductSource.products.first.name), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
