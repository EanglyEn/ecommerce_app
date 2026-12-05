import 'package:ecommerce_app/features/product/model/product.dart';

import 'package:ecommerce_app/features/payment/model/payment_method.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

class OrderItem {
  final Product product;
  final int quantity;
  final String? size;
  final String? color;

  const OrderItem({
    required this.product,
    required this.quantity,
    this.size,
    this.color,
  });

  String? get options => optionsLabel(size: size, color: color);

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        if (size != null) 'size': size,
        if (color != null) 'color': color,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        product: Product.fromJson(
          Map<String, dynamic>.from(json['product'] as Map),
        ),
        quantity: json['quantity'] as int? ?? 1,
        size: json['size'] as String?,
        color: json['color'] as String?,
      );
}

class Order {
  final String id;
  final DateTime date;
  final OrderStatus status;
  final List<OrderItem> items;
  final double total;
  final PaymentMethod? paymentMethod;
  final double? subtotal;
  final double discount;
  final double shipping;
  final String? promoCode;

  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.items,
    required this.total,
    this.paymentMethod,
    this.subtotal,
    this.discount = 0,
    this.shipping = 0,
    this.promoCode,
  });

  Order withStatus(OrderStatus next) => Order(
        id: id,
        date: date,
        status: next,
        items: items,
        total: total,
        paymentMethod: paymentMethod,
        subtotal: subtotal,
        discount: discount,
        shipping: shipping,
        promoCode: promoCode,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'status': status.name,
        'items': items.map((item) => item.toJson()).toList(),
        'total': total,
        if (paymentMethod != null) 'paymentMethod': paymentMethod!.name,
        if (subtotal != null) 'subtotal': subtotal,
        if (discount > 0) 'discount': discount,
        if (shipping > 0) 'shipping': shipping,
        if (promoCode != null) 'promoCode': promoCode,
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
        subtotal: (json['subtotal'] as num?)?.toDouble(),
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        shipping: (json['shipping'] as num?)?.toDouble() ?? 0,
        promoCode: json['promoCode'] as String?,
      );
}
