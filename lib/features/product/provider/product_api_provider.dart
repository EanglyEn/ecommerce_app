import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/network/api_client.dart';
import 'package:ecommerce_app/features/product/data/product_repository.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.dispose);
  return client;
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(apiClientProvider));
});

final remoteProductsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).getProducts();
});
