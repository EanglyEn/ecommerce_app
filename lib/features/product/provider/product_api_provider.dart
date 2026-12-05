import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/network/api_client.dart';
import 'package:ecommerce_app/core/network/api_config.dart';
import 'package:ecommerce_app/features/product/data/product_repository.dart';
import 'package:ecommerce_app/features/product/data/product_source.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.dispose);
  return client;
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(apiClientProvider));
});

final productSourceProvider = Provider<ProductSource>((ref) {
  if (ApiConfig.hasApi) {
    return ApiProductSource(ref.watch(productRepositoryProvider));
  }
  return const AssetProductSource();
});

class CatalogNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() =>
      ref.watch(productSourceProvider).fetchProducts();

  Future<void> refresh() async {
    final source = ref.read(productSourceProvider);
    final next = await AsyncValue.guard(source.fetchProducts);
    if (next.hasError && state.hasValue) {
      state = AsyncValue<List<Product>>.error(next.error!, next.stackTrace!)
          .copyWithPrevious(state);
      return;
    }
    state = next;
  }
}

final catalogProvider =
    AsyncNotifierProvider<CatalogNotifier, List<Product>>(CatalogNotifier.new);
