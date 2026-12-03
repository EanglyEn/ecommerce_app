import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/payment_method.dart';

final paymentMethodProvider =
    StateProvider.autoDispose<PaymentMethod?>((ref) => null);
