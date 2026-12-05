import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

const Map<String, IconData> categoryIcons = {
  'All': Icons.apps_rounded,
  'Electronics': Icons.headphones_rounded,
  'Footwear': Icons.directions_run_rounded,
  'Accessories': Icons.watch_rounded,
  'Home': Icons.chair_rounded,
  'Fitness': Icons.fitness_center_rounded,
};

final productListProvider = Provider<List<Product>>((ref) {
  return ref.watch(catalogProvider).valueOrNull ?? const [];
});

final categoryListProvider = Provider<List<String>>((ref) {
  final products = ref.watch(productListProvider);

  final categories = products.map((p) => p.category).toSet().toList()..sort();

  return ['All', ...categories];
});

final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

final searchQueryProvider = StateProvider<String>((ref) => '');

enum ProductSort {
  featured('Featured'),
  priceLowHigh('Price: low to high'),
  priceHighLow('Price: high to low'),
  topRated('Top rated'),
  biggestDiscount('Biggest discount');

  const ProductSort(this.label);
  final String label;
}

class ProductFilters {
  const ProductFilters({
    this.sort = ProductSort.featured,
    this.minPrice,
    this.maxPrice,
    this.minRating = 0,
    this.onSaleOnly = false,
  });

  final ProductSort sort;
  final double? minPrice;
  final double? maxPrice;
  final double minRating;
  final bool onSaleOnly;

  int get activeCount =>
      (sort != ProductSort.featured ? 1 : 0) +
      (minPrice != null || maxPrice != null ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (onSaleOnly ? 1 : 0);

  bool get narrowsResults =>
      minPrice != null || maxPrice != null || minRating > 0 || onSaleOnly;

  ProductFilters copyWith({
    ProductSort? sort,
    double? Function()? minPrice,
    double? Function()? maxPrice,
    double? minRating,
    bool? onSaleOnly,
  }) {
    return ProductFilters(
      sort: sort ?? this.sort,
      minPrice: minPrice != null ? minPrice() : this.minPrice,
      maxPrice: maxPrice != null ? maxPrice() : this.maxPrice,
      minRating: minRating ?? this.minRating,
      onSaleOnly: onSaleOnly ?? this.onSaleOnly,
    );
  }

  List<Product> apply(List<Product> products) {
    final result = products.where((p) {
      final price = p.discountedPrice;
      if (minPrice != null && price < minPrice!) return false;
      if (maxPrice != null && price > maxPrice!) return false;
      if (p.rating < minRating) return false;
      if (onSaleOnly && !p.hasDiscount) return false;
      return true;
    }).toList();

    switch (sort) {
      case ProductSort.featured:
        break;
      case ProductSort.priceLowHigh:
        result.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
      case ProductSort.priceHighLow:
        result.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
      case ProductSort.topRated:
        result.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSort.biggestDiscount:
        result.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    }
    return result;
  }
}

final productFiltersProvider =
    StateProvider<ProductFilters>((ref) => const ProductFilters());

final catalogPriceRangeProvider = Provider<RangeValues>((ref) {
  final products = ref.watch(productListProvider);
  if (products.isEmpty) return const RangeValues(0, 0);
  final prices = products.map((p) => p.discountedPrice);
  return RangeValues(
    prices.reduce((a, b) => a < b ? a : b).floorToDouble(),
    prices.reduce((a, b) => a > b ? a : b).ceilToDouble(),
  );
});

final filteredProductListProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final category = ref.watch(selectedCategoryProvider);
  final filters = ref.watch(productFiltersProvider);

  final matching = products.where((p) {
    final matchesCategory = category == 'All' || p.category == category;
    final matchesQuery = query.isEmpty ||
        p.name.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query);
    return matchesCategory && matchesQuery;
  }).toList();

  return filters.apply(matching);
});
