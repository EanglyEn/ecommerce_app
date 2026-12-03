import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderProvider = Provider<List<Order>>((ref) {
  final account = ref.watch(authProvider)?.email ?? '';
  return ref.watch(
          shoppingStoreProvider.select((data) => data.orders[account])) ??
      const [];
});
