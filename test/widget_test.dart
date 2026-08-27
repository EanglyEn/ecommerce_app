//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:ecommerce_app/features/order/model/order.dart';
import 'package:ecommerce_app/features/product/model/product.dart';

void main() {
  const product = Product(
    id: 'p1',
    name: 'Phone',
    description: 'A phone',
    price: 100,
    imageUrl: 'https://example.com/phone.png',
    category: 'Electronics',
    discountPercent: 10,
  );

  test('cart item survives JSON serialization', () {
    const item = CartItem(product: product, quantity: 2);

    final restored = CartItem.fromJson(item.toJson());

    expect(restored.product.id, product.id);
    expect(restored.quantity, 2);
    expect(restored.totalPrice, 180);
  });

  test('order survives JSON serialization', () {
    final order = Order(
      id: 'order-1',
      date: DateTime(2026, 8, 27),
      status: OrderStatus.processing,
      items: const [OrderItem(product: product, quantity: 1)],
      total: 90,
    );

    final restored = Order.fromJson(order.toJson());

    expect(restored.id, order.id);
    expect(restored.status, OrderStatus.processing);
    expect(restored.items.single.product.name, 'Phone');
    expect(restored.total, 90);
  });
}
