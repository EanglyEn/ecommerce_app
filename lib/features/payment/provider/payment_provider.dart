import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PaymentMethod { cashOnDelivery, card, mobileWallet }

final paymentMethodProvider = StateProvider<PaymentMethod?>((ref) => null);
