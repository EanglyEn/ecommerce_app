import 'dart:convert';

import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/address/provider/address_provider.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/checkout/provider/checkout_provider.dart';
import 'package:ecommerce_app/features/notification/provider/notification_provider.dart';
import 'package:ecommerce_app/features/order/provider/order_provider.dart';
import 'package:ecommerce_app/features/payment/model/payment_method.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Preferences implements SharedPreferences {
  final values = <String, String>{};
  bool failShoppingWrite = false;

  @override
  String? getString(String key) => values[key];
  @override
  bool containsKey(String key) => values.containsKey(key);
  @override
  Set<String> getKeys() => values.keys.toSet();
  @override
  Future<bool> remove(String key) async {
    values.remove(key);
    return true;
  }

  @override
  Future<void> reload() async {}
  @override
  Future<bool> setString(String key, String value) async {
    if (failShoppingWrite && key == ShoppingStore.key) return false;
    values[key] = value;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const product = Product(
      id: 'p1',
      name: 'Phone',
      description: '',
      price: 100,
      category: 'Electronics',
      imageUrl: 'image.jpg',
      discountPercent: 10);

  test(
      'offline accounts verify credentials across restarts and isolate order history',
      () async {
    final prefs = _Preferences();
    ProviderContainer open() {
      final container = ProviderContainer(overrides: [
        preferencesProvider.overrideWithValue(prefs),
        testCatalogOverride
      ]);
      addTearDown(container.dispose);
      return container;
    }

    final app = open();
    final auth = app.read(authProvider.notifier);
    const password = 'my-demo-password';
    expect(await auth.signIn(email: 'user@example.com', password: password),
        isFalse);
    expect(
        await auth.register(
            name: 'User', email: ' User@Example.com ', password: password),
        isTrue);
    expect(
        await auth.register(
            name: 'Other',
            email: 'user@example.com',
            password: 'another-password'),
        isFalse);
    expect(prefs.values.values.join(), isNot(contains(password)));

    final cart = app.read(cartControllerProvider);
    await cart.addProduct(product, quantity: 2);
    final checkout = app.read(checkoutControllerProvider);
    prefs.failShoppingWrite = true;
    await expectLater(
        checkout.placeOrder(PaymentMethod.card), throwsStateError);
    expect(app.read(cartProvider).single.quantity, 2);
    expect(app.read(orderProvider), isEmpty);
    prefs.failShoppingWrite = false;

    final attempts = await Future.wait([
      checkout.placeOrder(PaymentMethod.card),
      checkout.placeOrder(PaymentMethod.card)
    ]);
    expect(attempts.first?.total, 180);
    expect(attempts.last, isNull);
    expect(app.read(notificationProvider).single.orderId, attempts.first!.id);
    expect(app.read(cartProvider), isEmpty);
    auth.signOut();
    expect(app.read(orderProvider), isEmpty);
    expect(app.read(notificationProvider), isEmpty);
    await expectLater(
        checkout.placeOrder(PaymentMethod.card), throwsStateError);

    final reopened = open();
    final login = reopened.read(authProvider.notifier);
    expect(
        await login.register(
            name: 'Other', email: 'other@example.com', password: password),
        isTrue);
    expect(reopened.read(orderProvider), isEmpty);
    login.signOut();
    expect(
        await login.signIn(
            email: 'user@example.com', password: 'wrong-password'),
        isFalse);
    expect(reopened.read(authProvider), isNull);
    expect(await login.signIn(email: 'USER@example.com', password: password),
        isTrue);
    expect(
        reopened.read(orderProvider).single.paymentMethod, PaymentMethod.card);
    expect(reopened.read(orderProvider).single.id, attempts.first!.id);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test(
      'saved addresses, password changes and deletion stay scoped to their account',
      () async {
    final prefs = _Preferences();
    ProviderContainer open() {
      final app = ProviderContainer(overrides: [
        preferencesProvider.overrideWithValue(prefs),
        testCatalogOverride
      ]);
      addTearDown(app.dispose);
      return app;
    }

    const email = 'owner@example.com';
    const oldPassword = 'original-pass';
    const newPassword = 'changed-pass';
    final app = open();
    final auth = app.read(authProvider.notifier);
    expect(() => app.read(addressControllerProvider).add('Home', 'Main St'),
        throwsStateError);
    await auth.register(
        name: 'Other', email: 'other@example.com', password: oldPassword);
    await app.read(addressControllerProvider).add('Other home', 'Other street');
    auth.signOut();
    await auth.register(name: 'Owner', email: email, password: oldPassword);
    expect(app.read(addressListProvider), isEmpty);
    expect(() => app.read(addressControllerProvider).add(' ', 'Main St'),
        throwsArgumentError);
    await app.read(addressControllerProvider).add(' Home ', ' Main St ');
    await app.read(addressControllerProvider).add('Office', 'Office St');
    expect(
        app.read(addressListProvider).map((a) => a.isDefault), [true, false]);
    expect(app.read(addressListProvider).first.fullAddress, 'Main St');
    await app.read(cartControllerProvider).addProduct(product);
    await app
        .read(checkoutControllerProvider)
        .placeOrder(PaymentMethod.cashOnDelivery);
    expect(await auth.changePassword('incorrect', newPassword), isFalse);
    expect(await auth.changePassword(oldPassword, newPassword), isTrue);

    final restarted = open();
    final login = restarted.read(authProvider.notifier);
    expect(await login.signIn(email: email, password: oldPassword), isFalse);
    expect(await login.signIn(email: email, password: newPassword), isTrue);
    expect(restarted.read(addressListProvider).map((a) => a.label),
        ['Home', 'Office']);
    expect(await login.deleteAccount('incorrect'), isFalse);
    expect(restarted.read(orderProvider), hasLength(1));
    expect(restarted.read(authProvider)?.email, email);
    // Interrupt deletion after credentials are invalidated and before data cleanup.
    prefs.failShoppingWrite = true;
    await expectLater(login.deleteAccount(newPassword), throwsStateError);
    expect(restarted.read(authProvider), isNull);
    prefs.failShoppingWrite = false;
    final recovered = open();
    final after = recovered.read(authProvider.notifier);
    expect(await after.signIn(email: email, password: newPassword), isFalse);
    expect(prefs.containsKey('account.v1.$email'), isFalse);
    final stored = recovered.read(shoppingStoreProvider);
    expect(stored.addresses.containsKey(email), isFalse);
    expect(stored.orders.containsKey(email), isFalse);
    expect(stored.notifications.containsKey(email), isFalse);
    expect(
        await after.register(
            name: 'New account', email: email, password: newPassword),
        isTrue);
    expect(recovered.read(addressListProvider), isEmpty);
    expect(recovered.read(orderProvider), isEmpty);
    after.signOut();
    expect(
        await after.signIn(email: 'other@example.com', password: oldPassword),
        isTrue);
    expect(recovered.read(addressListProvider).single.label, 'Other home');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a legacy guest cart survives moving to the new storage format',
      () async {
    final prefs = _Preferences();
    prefs.values['cart_items'] =
        jsonEncode([const CartItem(product: product).toJson()]);
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride
    ]);
    addTearDown(container.dispose);
    expect(container.read(cartProvider).single.quantity, 1);
    await Future.wait([
      container.read(cartControllerProvider).incrementQuantity('p1'),
      container.read(cartControllerProvider).incrementQuantity('p1'),
    ]);
    expect(ShoppingData.load(prefs).cart.single.quantity, 3);
  });
}
