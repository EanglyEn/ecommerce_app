import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/app/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/checkout/provider/checkout_provider.dart';
import '../provider/payment_provider.dart';

class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  String _label(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        return 'Cash on delivery';
      case PaymentMethod.card:
        return 'Credit or debit card';
      case PaymentMethod.mobileWallet:
        return 'Mobile wallet';
    }
  }

  IconData _icon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        return Icons.local_shipping_outlined;
      case PaymentMethod.card:
        return Icons.credit_card_outlined;
      case PaymentMethod.mobileWallet:
        return Icons.account_balance_wallet_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final total = ref.watch(cartTotalProvider);
    final selected = ref.watch(paymentMethodProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Choose payment method', style: AppText.heading.copyWith(fontSize: 20, color: colors.ink)),
          const SizedBox(height: 8),
          Text('Select how you want to pay for this order.', style: AppText.body.copyWith(color: colors.muted)),
          const SizedBox(height: 20),
          ...PaymentMethod.values.map((method) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RadioListTile<PaymentMethod>(
                value: method,
                groupValue: selected,
                onChanged: (value) => ref.read(paymentMethodProvider.notifier).state = value,
                title: Text(_label(method)),
                secondary: Icon(_icon(method), color: AppColors.brand),
                tileColor: colors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            );
          }),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Order total', style: AppText.body), Text('\$${total.toStringAsFixed(2)}', style: AppText.heading.copyWith(color: AppColors.brand, fontSize: 20))]),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: selected == null
                  ? null
                  : () {
                      final order = ref.read(checkoutControllerProvider).placeOrder();
                      if (order == null) return;
                      AppSnackBar.success(context, 'Order placed successfully!');
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
              child: const Text('Confirm payment'),
            ),
          ),
        ],
      ),
    );
  }
}
