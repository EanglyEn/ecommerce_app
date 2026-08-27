import 'package:ecommerce_app/core/network/api_client.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

class ProductRepository {
  final ApiClient _api;

  const ProductRepository(this._api);

  Future<List<Product>> getProducts() async {
    final response = await _api.get('/products');
    final values = response is Map<String, dynamic>
        ? response['data']
        : response;

    if (values is! List) {
      throw const FormatException('Expected a product list from the API.');
    }

    return values
        .map(
          (value) => Product.fromJson(
            Map<String, dynamic>.from(value as Map),
          ),
        )
        .toList();
  }

  Future<Product> getProduct(String id) async {
    final response = await _api.get('/products/$id');
    final value = response is Map<String, dynamic> && response['data'] != null
        ? response['data']
        : response;

    if (value is! Map) {
      throw const FormatException('Expected a product from the API.');
    }

    return Product.fromJson(Map<String, dynamic>.from(value));
  }
}
