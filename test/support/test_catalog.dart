import 'dart:convert';
import 'dart:io';

import 'package:ecommerce_app/features/product/data/product_source.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';

class TestProductSource implements ProductSource {
  const TestProductSource();

  static final List<Product> products = parseProducts(
      jsonDecode(File('assets/data/products.json').readAsStringSync()));

  @override
  Future<List<Product>> fetchProducts() => Future.value(products);
}

final testCatalogOverride =
    productSourceProvider.overrideWithValue(const TestProductSource());
