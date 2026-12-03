class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final int discountPercent;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.rating = 4.5,
    this.discountPercent = 0,
  });

  // Older carts and orders store the original catalog photo URL.
  String get imageAsset {
    if (imageUrl.startsWith('assets/')) return imageUrl;
    final parts = Uri.tryParse(imageUrl)?.pathSegments;
    final filename = parts == null || parts.isEmpty ? 'unknown' : parts.last;
    return 'assets/store/$filename.jpg';
  }

  bool get hasDiscount => discountPercent > 0;

  double get discountedPrice =>
      hasDiscount ? price - (price * discountPercent / 100) : price;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'category': category,
        'rating': rating,
        'discountPercent': discountPercent,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        imageUrl: json['imageUrl'] as String,
        category: json['category'] as String,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
        discountPercent: json['discountPercent'] as int? ?? 0,
      );
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.discountedPrice * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(
          Map<String, dynamic>.from(json['product'] as Map),
        ),
        quantity: json['quantity'] as int? ?? 1,
      );
}
