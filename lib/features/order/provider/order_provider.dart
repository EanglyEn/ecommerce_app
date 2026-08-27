import 'package:ecommerce_app/core/storage/app_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app/features/order/model/order.dart';
import 'dart:async';


class OrderNotifier extends StateNotifier<List<Order>> {
  OrderNotifier() : super([]) {
    _restore();
  }

  Future<void> _restore() async {
    state = await AppStorage.loadOrders();
  }

  void addOrder(Order order) {
    state = [order, ...state];
    unawaited(AppStorage.saveOrders(state));
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, List<Order>>(
  (ref) => OrderNotifier(),
);