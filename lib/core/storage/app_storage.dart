import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecommerce_app/features/product/model/product.dart';

class AppStorage {
  static const _wishlistKey = 'wishlist_products';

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
