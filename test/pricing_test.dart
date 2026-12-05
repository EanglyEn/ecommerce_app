import 'package:ecommerce_app/features/checkout/model/pricing.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product(double price, {int discount = 0}) => Product(
      id: 'x$price',
      name: 'Item',
      description: '',
      price: price,
      imageUrl: 'assets/store/x.jpg',
      category: 'Test',
      discountPercent: discount,
    );

void main() {
  test('small orders pay shipping, larger ones ship free', () {
    final small = CartQuote.of([CartItem(product: _product(20))], null);
    expect(small.shipping, StorePricing.shippingFee);
    expect(small.total, closeTo(20 + StorePricing.shippingFee, 0.001));
    expect(small.untilFreeShipping, closeTo(30, 0.001));

    final big =
        CartQuote.of([CartItem(product: _product(30), quantity: 2)], null);
    expect(big.shipping, 0);
    expect(big.total, 60);
  });

  test('sale prices count toward the subtotal and savings', () {
    final quote =
        CartQuote.of([CartItem(product: _product(100, discount: 20))], null);
    expect(quote.listPrice, 100);
    expect(quote.subtotal, 80);
    expect(quote.productSavings, 20);
  });

  test('promo codes discount, respect minimums and can waive shipping', () {
    final cart = [CartItem(product: _product(40))];
    final save10 = CartQuote.of(cart, StorePricing.find('save10'));
    expect(save10.promoDiscount, 4);
    expect(save10.total, closeTo(36 + StorePricing.shippingFee, 0.001));

    final tooSmall = CartQuote.of(
        [CartItem(product: _product(20))], StorePricing.find('WELCOME5'));
    expect(tooSmall.promo, isNull);
    expect(tooSmall.promoDiscount, 0);

    final freeShip = CartQuote.of(cart, StorePricing.find('FREESHIP'));
    expect(freeShip.shipping, 0);
    expect(freeShip.total, 40);

    expect(StorePricing.find('nope'), isNull);
  });

  test('an empty cart costs nothing', () {
    final quote = CartQuote.of(const [], null);
    expect(quote.total, 0);
    expect(quote.shipping, 0);
  });
}
