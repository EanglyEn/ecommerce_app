import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:ecommerce_app/features/product/data/product_repository.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

abstract class ProductSource {
  Future<List<Product>> fetchProducts();
}

List<Product> parseProducts(dynamic payload) {
  final values = payload is Map<String, dynamic> ? payload['data'] : payload;
  if (values is! List) {
    throw const FormatException('Expected a product list.');
  }
  return values
      .map((value) => Product.fromJson(Map<String, dynamic>.from(value as Map)))
      .toList();
}

class AssetProductSource implements ProductSource {
  const AssetProductSource({
    this.bundle,
    this.path = 'assets/data/products.json',
    this.delay = const Duration(milliseconds: 450),
  });

  final AssetBundle? bundle;
  final String path;
  final Duration delay;

  @override
  Future<List<Product>> fetchProducts() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final raw = await (bundle ?? rootBundle).loadString(path, cache: false);
    return parseProducts(jsonDecode(raw));
  }
}

class ApiProductSource implements ProductSource {
  const ApiProductSource(this.repository);

  final ProductRepository repository;

  @override
  Future<List<Product>> fetchProducts() => repository.getProducts();
}
