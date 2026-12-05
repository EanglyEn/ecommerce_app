import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';

class RecentlyViewedNotifier extends StateNotifier<List<String>> {
  RecentlyViewedNotifier(this._prefs)
      : super(_prefs.getStringList(storageKey) ?? const []);

  static const storageKey = 'recently_viewed';
  static const limit = 12;

  final SharedPreferences _prefs;

  void add(String id) {
    final next =
        [id, ...state.where((item) => item != id)].take(limit).toList();
    if (listEquals(next, state)) return;
    state = next;
    _prefs.setStringList(storageKey, next).ignore();
  }

  void clear() {
    state = const [];
    _prefs.remove(storageKey).ignore();
  }
}

final recentlyViewedIdsProvider =
    StateNotifierProvider<RecentlyViewedNotifier, List<String>>(
  (ref) => RecentlyViewedNotifier(ref.watch(preferencesProvider)),
);

final recentlyViewedProvider = Provider<List<Product>>((ref) {
  final byId = {
    for (final product in ref.watch(productListProvider)) product.id: product,
  };
  return [
    for (final id in ref.watch(recentlyViewedIdsProvider))
      if (byId[id] case final product?) product,
  ];
});

final relatedProductsProvider =
    Provider.family<List<Product>, String>((ref, productId) {
  final products = ref.watch(productListProvider);
  Product? current;
  for (final product in products) {
    if (product.id == productId) current = product;
  }
  if (current == null) return const [];
  final category = current.category;
  final related = products
      .where((p) => p.id != productId && p.category == category)
      .toList()
    ..sort((a, b) => b.rating.compareTo(a.rating));
  return related.take(8).toList();
});
