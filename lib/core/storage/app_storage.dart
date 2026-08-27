import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/notification/model/notification.dart';

class AppStorage {
  static const _cartKey = 'cart_items';
  static const _wishlistKey = 'wishlist_products';
  static const _ordersKey = 'orders';
  static const _notificationsKey = 'notifications';

  static Future<List<CartItem>> loadCart() async {
    final values = await _readList(_cartKey);
    return values.map(CartItem.fromJson).toList();
  }

  static Future<void> saveCart(List<CartItem> items) {
    return _writeList(_cartKey, items.map((item) => item.toJson()).toList());
  }

  static Future<List<Product>> loadWishlist() async {
    final values = await _readList(_wishlistKey);
    return values.map(Product.fromJson).toList();
  }

  static Future<void> saveWishlist(List<Product> products) {
    return _writeList(
      _wishlistKey,
      products.map((product) => product.toJson()).toList(),
    );
  }

  static Future<List<Order>> loadOrders() async {
    final values = await _readList(_ordersKey);
    return values.map(Order.fromJson).toList();
  }

  static Future<void> saveOrders(List<Order> orders) {
    return _writeList(_ordersKey, orders.map((order) => order.toJson()).toList());
  }

  static Future<List<Notification>> loadNotifications() async {
    final values = await _readList(_notificationsKey);
    return values.map(Notification.fromJson).toList();
  }

  static Future<void> saveNotifications(List<Notification> notifications) {
    return _writeList(
      _notificationsKey,
      notifications.map((notification) => notification.toJson()).toList(),
    );
  }

  static Future<List<Map<String, dynamic>>> _readList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(key);
    if (encoded == null) return [];

    try {
      final decoded = jsonDecode(encoded) as List<dynamic>;
      return decoded
          .map((value) => Map<String, dynamic>.from(value as Map))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static Future<void> _writeList(
    String key,
    List<Map<String, dynamic>> values,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(values));
  }
}
