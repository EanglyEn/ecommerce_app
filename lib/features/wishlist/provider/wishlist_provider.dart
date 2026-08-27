import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/core/storage/app_storage.dart';

class WishlistNotifier extends StateNotifier<List<Product>> {
  WishlistNotifier() : super([]) {
    _restore();
  }

  Future<void> _restore() async {
    state = await AppStorage.loadWishlist();
  }

  void _persist() {
    unawaited(AppStorage.saveWishlist(state));
  }

  bool isWishlisted(Product product) {
    return state.any((p) => p.id == product.id);
  }

  void toggle(Product product) {
    if (isWishlisted(product)) {
      state = state.where((p) => p.id != product.id).toList();
    } else {
      state = [...state, product];
    }
    _persist();
  }

  void remove(Product product) {
    state = state.where((p) => p.id != product.id).toList();
    _persist();
  }
}

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, List<Product>>(
  (ref) => WishlistNotifier(),
);