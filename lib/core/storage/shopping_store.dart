import 'dart:convert';

import 'package:ecommerce_app/features/address/model/address.dart';

import 'package:ecommerce_app/features/notification/model/notification.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'preferences_provider.dart';

class ShoppingData {
  final List<CartItem> cart;
  final Map<String, List<Address>> addresses;
  final Map<String, List<Order>> orders;
  final Map<String, List<Notification>> notifications;

  const ShoppingData(
      {required this.cart,
      required this.orders,
      required this.notifications,
      this.addresses = const {}});

  ShoppingData copyWith({
    List<CartItem>? cart,
    Map<String, List<Address>>? addresses,
    Map<String, List<Order>>? orders,
    Map<String, List<Notification>>? notifications,
  }) =>
      ShoppingData(
        cart: cart ?? this.cart,
        addresses: addresses ?? this.addresses,
        orders: orders ?? this.orders,
        notifications: notifications ?? this.notifications,
      );

  Map<String, dynamic> toJson() => {
        'cart': cart,
        'orders': orders,
        'notifications': notifications,
        'addresses': addresses
      };

  static List<T> _list<T>(
          dynamic value, T Function(Map<String, dynamic>) decode) =>
      (value as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(decode)
          .toList();

  static Map<String, List<T>> _byAccount<T>(
          dynamic value, T Function(Map<String, dynamic>) decode) =>
      (value as Map<String, dynamic>)
          .map((key, items) => MapEntry(key, _list(items, decode)));

  factory ShoppingData.load(SharedPreferences prefs) {
    final saved = prefs.getString(ShoppingStore.key);
    if (saved != null) {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      return ShoppingData(
        cart: _list(data['cart'], CartItem.fromJson),
        addresses: _byAccount(
            data['addresses'] ?? <String, dynamic>{}, Address.fromJson),
        orders: _byAccount(data['orders'], Order.fromJson),
        notifications: _byAccount(data['notifications'], Notification.fromJson),
      );
    }
    // Previous versions stored device-wide lists. Keep them in guest history.
    List<T> legacy<T>(String key, T Function(Map<String, dynamic>) decode) {
      final raw = prefs.getString(key);
      if (raw == null) return [];
      try {
        return _list(jsonDecode(raw), decode);
      } on FormatException {
        return [];
      } on TypeError {
        return [];
      }
    }

    return ShoppingData(
      cart: legacy('cart_items', CartItem.fromJson),
      orders: {'': legacy('orders', Order.fromJson)},
      notifications: {'': legacy('notifications', Notification.fromJson)},
    );
  }
}

final shoppingStoreProvider =
    StateNotifierProvider<ShoppingStore, ShoppingData>(
  (ref) => ShoppingStore(ref.watch(preferencesProvider)),
);

class ShoppingStore extends StateNotifier<ShoppingData> {
  static const key = 'shopping.v1';
  final SharedPreferences _prefs;
  Future<void> _pending = Future.value();

  ShoppingStore(this._prefs) : super(ShoppingData.load(_prefs));

  Future<void> removeAccountData(String email) =>
      update((data) => data.copyWith(
            addresses: {...data.addresses}..remove(email),
            orders: {...data.orders}..remove(email),
            notifications: {...data.notifications}..remove(email),
          ));

  // Apply edits in tap order. A checkout commits the receipt, notification and
  // empty cart in one write, so a retry cannot save the same cart twice.
  Future<void> update(ShoppingData Function(ShoppingData) change) {
    final write = _pending.then((_) async {
      final next = change(state);
      if (identical(next, state)) return;
      await savePreference(_prefs, key, jsonEncode(next));
      state = next;
    });
    _pending = write.catchError((Object _) {});
    return write;
  }
}
