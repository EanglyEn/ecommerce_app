import 'package:ecommerce_app/features/product/model/product.dart';

class PromoCode {
  final String code;
  final String description;
  final double percentOff;
  final double amountOff;
  final double minSubtotal;
  final bool freeShipping;

  const PromoCode({
    required this.code,
    required this.description,
    this.percentOff = 0,
    this.amountOff = 0,
    this.minSubtotal = 0,
    this.freeShipping = false,
  });
}

class StorePricing {
  static const freeShippingFrom = 50.0;
  static const shippingFee = 4.99;

  static const promoCodes = [
    PromoCode(
        code: 'SAVE10', description: '10% off your order', percentOff: 10),
    PromoCode(
      code: 'WELCOME5',
      description: '\$5 off orders over \$25',
      amountOff: 5,
      minSubtotal: 25,
    ),
    PromoCode(
      code: 'FREESHIP',
      description: 'Free shipping',
      freeShipping: true,
    ),
  ];

  static PromoCode? find(String code) {
    final wanted = code.trim().toUpperCase();
    for (final promo in promoCodes) {
      if (promo.code == wanted) return promo;
    }
    return null;
  }

  const StorePricing._();
}

class CartQuote {
  final double listPrice;
  final double subtotal;
  final double promoDiscount;
  final double shipping;
  final PromoCode? promo;

  const CartQuote({
    required this.listPrice,
    required this.subtotal,
    required this.promoDiscount,
    required this.shipping,
    this.promo,
  });

  factory CartQuote.of(List<CartItem> cart, PromoCode? promo) {
    double round(double value) => (value * 100).roundToDouble() / 100;
    final listPrice = round(cart.fold(
        0.0, (sum, item) => sum + item.product.price * item.quantity));
    final subtotal =
        round(cart.fold(0.0, (sum, item) => sum + item.totalPrice));
    final eligible = promo != null && subtotal >= promo.minSubtotal;
    final applied = eligible ? promo : null;
    var discount = 0.0;
    if (applied != null) {
      discount = subtotal * applied.percentOff / 100 + applied.amountOff;
      discount = round(discount.clamp(0, subtotal).toDouble());
    }
    final freeShipping = cart.isEmpty ||
        (applied?.freeShipping ?? false) ||
        subtotal - discount >= StorePricing.freeShippingFrom;
    return CartQuote(
      listPrice: listPrice,
      subtotal: subtotal,
      promoDiscount: discount,
      shipping: freeShipping ? 0 : StorePricing.shippingFee,
      promo: applied,
    );
  }

  double get productSavings => listPrice - subtotal;

  double get total =>
      ((subtotal - promoDiscount + shipping) * 100).roundToDouble() / 100;

  double get untilFreeShipping => shipping == 0
      ? 0
      : StorePricing.freeShippingFrom - (subtotal - promoDiscount);
}
