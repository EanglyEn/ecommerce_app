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

final filteredProductListProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productListProvider);

  final query = ref.watch(searchQueryProvider).toLowerCase().trim();

  final category = ref.watch(selectedCategoryProvider);

  return products.where((p) {
    final matchesCategory = category == 'All' || p.category == category;

    final matchesQuery = query.isEmpty ||
        p.name.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query);

    return matchesCategory && matchesQuery;
  }).toList();
});
