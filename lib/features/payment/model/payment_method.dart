enum PaymentMethod {
  cashOnDelivery('Cash on delivery'),
  card('Credit or debit card'),
  mobileWallet('Mobile wallet');

  const PaymentMethod(this.label);
  final String label;
}
