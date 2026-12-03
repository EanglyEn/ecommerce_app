import 'package:ecommerce_app/features/product/model/product.dart';

import 'package:ecommerce_app/features/payment/model/payment_method.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

class OrderItem {
  final Product product;
  final int quantity;

  const OrderItem({
    required this.product,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        product: Product.fromJson(
          Map<String, dynamic>.from(json['product'] as Map),
        ),
        quantity: json['quantity'] as int? ?? 1,
      );
}

class Order {
  final String id;
  final DateTime date;
  final OrderStatus status;
  final List<OrderItem> items;
  final double total;
  final PaymentMethod? paymentMethod;

  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.items,
    required this.total,
    this.paymentMethod,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'status': status.name,
        'items': items.map((item) => item.toJson()).toList(),
        'total': total,
        if (paymentMethod != null) 'paymentMethod': paymentMethod!.name,
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        status: OrderStatus.values.byName(json['status'] as String),
        items: (json['items'] as List<dynamic>)
            .map(
              (item) => OrderItem.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        total: (json['total'] as num).toDouble(),
        paymentMethod: json['paymentMethod'] == null
            ? null
            : PaymentMethod.values.byName(json['paymentMethod'] as String),
      );
}
