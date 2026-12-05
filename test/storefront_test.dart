import 'package:ecommerce_app/core/navigation/main_shell.dart';
import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/core/localization/app_localizations.dart';
import 'package:ecommerce_app/features/address/provider/address_provider.dart';
import 'package:ecommerce_app/features/address/ui/addresses_screen.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/home/ui/home_screen.dart';
import 'package:ecommerce_app/features/order/provider/order_provider.dart';
import 'package:ecommerce_app/features/payment/model/payment_method.dart';
import 'package:ecommerce_app/features/payment/ui/payment_screen.dart';
import 'package:ecommerce_app/features/product/ui/product_detail_screen.dart';
import 'package:ecommerce_app/features/settings/ui/settings_screen.dart';
import 'package:ecommerce_app/features/checkout/model/pricing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'offline account forms validate input, save an address and allow cancelling deletion',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride
    ]);
    addTearDown(container.dispose);
    container.read(shoppingStoreProvider);
    await tester.runAsync(() => container.read(authProvider.notifier).register(
          name: 'Shopper',
          email: 'shopper@example.com',
          password: 'test-password',
        ));
    Future<void> show(Widget screen) =>
        tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: screen),
        ));

    await show(const AddressesScreen());
    await tester.tap(find.text('Add new address'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save address'));
    await tester.pump();
    expect(find.text('Enter an address label.'), findsOneWidget);
    expect(find.text('Enter a full address.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), '25 Main Street');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('25 Main Street'), findsOneWidget);
    expect(container.read(addressListProvider).single.isDefault, isTrue);

    await show(const SettingsScreen());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'test-password');
    await tester.enterText(find.byType(TextFormField).at(1), 'new-password');
    await tester.enterText(find.byType(TextFormField).at(2), 'mismatch');
    await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
    await tester.pumpAndSettle();
    expect(find.text('The new passwords do not match.'), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Permanently delete shopper@example.com'),
        findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(container.read(authProvider)?.email, 'shopper@example.com');
    expect(container.read(addressListProvider), hasLength(1));
  });

  testWidgets(
      'demo checkout keeps the cart on sign-in cancellation and saves the selected method',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride
    ]);
    addTearDown(container.dispose);
    await container
        .read(cartControllerProvider)
        .addProduct(TestProductSource.products.first);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
          home: PaymentScreen(), onGenerateRoute: AppRouter.onGenerateRoute),
    ));
    await tester.tap(find.text('Mobile wallet'));
    await tester.pump();
    await tester.tap(find.text('Sign in to save demo order'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(container.read(cartProvider), hasLength(1));
    expect(container.read(orderProvider), isEmpty);

    await tester.runAsync(() => container.read(authProvider.notifier).register(
          name: 'Shopper',
          email: 'shopper@example.com',
          password: 'demo-password',
        ));
    await tester.pump();
    await tester.tap(find.text('Save demo order'));
    await tester.pumpAndSettle();
    expect(container.read(orderProvider).single.paymentMethod,
        PaymentMethod.mobileWallet);
    expect(container.read(cartProvider), isEmpty);
    final order = container.read(orderProvider).single;
    final price = TestProductSource.products.first.discountedPrice;
    expect(order.subtotal, closeTo(price, 0.005));
    expect(order.shipping,
        price >= StorePricing.freeShippingFrom ? 0 : StorePricing.shippingFee);
    expect(order.total, closeTo(price + order.shipping, 0.005));
    expect(find.textContaining('Order placed'), findsOneWidget);
    expect(find.textContaining(order.id), findsWidgets);
  });

  testWidgets('search can recover from an empty result without restarting',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        testCatalogOverride
      ],
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump();
    final search = tester.widget<TextField>(find.byType(TextField)).controller!;
    await tester.enterText(
        find.byType(TextField), 'no such item in the catalog');
    await tester.pump();
    expect(find.text('No products found'), findsOneWidget);
    final clear = find.text('Clear filters');
    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pump();
    expect(search.text, isEmpty);
    expect(find.text('No products found'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('phone and desktop widths select the matching storefront layout',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride
    ]);
    addTearDown(container.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
          home: MainShell(), onGenerateRoute: AppRouter.onGenerateRoute),
    ));
    Scaffold shell() => tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(shell().bottomNavigationBar, isNotNull);
    tester.view.physicalSize = const Size(1280, 900);
    await tester.pump();
    expect(shell().bottomNavigationBar, isNull);
    final product = TestProductSource.products.first;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: ProductDetailScreen(product: product)),
    ));
    expect(shell().bottomNavigationBar, isNull);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    expect(shell().bottomNavigationBar, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
