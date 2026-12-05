class ProductColor {
  final String name;
  final int value;

  const ProductColor({required this.name, required this.value});

  Map<String, dynamic> toJson() => {
        'name': name,
        'hex': '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
      };

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    final hex = (json['hex'] as String? ?? '#888888').replaceFirst('#', '');
    return ProductColor(
      name: json['name'] as String,
      value: 0xFF000000 | int.parse(hex, radix: 16),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final int discountPercent;
  final List<String> sizes;
  final List<ProductColor> colors;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.rating = 4.5,
    this.discountPercent = 0,
    this.sizes = const [],
    this.colors = const [],
  });

  // Older carts and orders store the original catalog photo URL.
  String get imageAsset {
    if (imageUrl.startsWith('assets/')) return imageUrl;
    final parts = Uri.tryParse(imageUrl)?.pathSegments;
    final filename = parts == null || parts.isEmpty ? 'unknown' : parts.last;
    return 'assets/store/$filename.jpg';
  }

  bool get hasDiscount => discountPercent > 0;

  bool get hasOptions => sizes.isNotEmpty || colors.isNotEmpty;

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
        if (sizes.isNotEmpty) 'sizes': sizes,
        if (colors.isNotEmpty)
          'colors': colors.map((color) => color.toJson()).toList(),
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
        sizes: [
          for (final size in json['sizes'] as List? ?? const []) '$size',
        ],
        colors: [
          for (final color in json['colors'] as List? ?? const [])
            ProductColor.fromJson(Map<String, dynamic>.from(color as Map)),
        ],
      );
}

String cartLineKey(String productId, {String? size, String? color}) =>
    size == null && color == null
        ? productId
        : '$productId|${size ?? ''}|${color ?? ''}';

String? optionsLabel({String? size, String? color}) {
  final parts = [
    if (size != null) 'Size $size',
    if (color != null) color,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

class CartItem {
  final Product product;
  final int quantity;
  final String? size;
  final String? color;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.size,
    this.color,
  });

  String get key => cartLineKey(product.id, size: size, color: color);

  String? get options => optionsLabel(size: size, color: color);

  double get totalPrice => product.discountedPrice * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      size: size,
      color: color,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        if (size != null) 'size': size,
        if (color != null) 'color': color,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(
          Map<String, dynamic>.from(json['product'] as Map),
        ),
        quantity: json['quantity'] as int? ?? 1,
        size: json['size'] as String?,
        color: json['color'] as String?,
      );
}
