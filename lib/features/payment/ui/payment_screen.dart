import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';
import 'package:ecommerce_app/features/cart/provider/cart_provider.dart';
import 'package:ecommerce_app/features/checkout/provider/checkout_provider.dart';
import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import '../model/payment_method.dart';
import '../provider/payment_provider.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _saving = false;

  Future<void> _confirm(PaymentMethod selected) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (ref.read(authProvider) == null) {
        final signedIn = await Navigator.of(context).pushNamed(AppRoutes.auth);
        if (!mounted || signedIn != true) return;
      }
      final order =
          await ref.read(checkoutControllerProvider).placeOrder(selected);
      if (!mounted || order == null) return;
      ref.read(shellTabProvider.notifier).state = 0;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.orderDetail,
        (route) => route.isFirst,
        arguments: order,
      );
      AppSnackBar.success(context, 'Order placed! Thanks for shopping.');
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context,
            'Could not save the demo order. Your cart is still available.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final total = ref.watch(cartQuoteProvider).total;
    final selected = ref.watch(paymentMethodProvider);
    final hasItems = ref.watch(cartProvider).isNotEmpty;
    final signedIn = ref.watch(authProvider) != null;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: const Text('Demo checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Simulated payment method',
              style: AppText.heading.copyWith(fontSize: 20, color: colors.ink)),
          const SizedBox(height: 8),
          Text(
              'This simulation saves an order on this device. No money is collected and nothing is shipped.',
              style: AppText.body.copyWith(color: colors.muted)),
          const SizedBox(height: 20),
          ...PaymentMethod.values.map((method) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RadioListTile<PaymentMethod>(
                value: method,
                groupValue: selected,
                onChanged: _saving
                    ? null
                    : (value) =>
                        ref.read(paymentMethodProvider.notifier).state = value,
                title: Text(method.label),
                secondary: Icon(_icon(method), color: AppColors.brand),
                tileColor: colors.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            );
          }),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Order total', style: AppText.body),
            Text('\$${total.toStringAsFixed(2)}',
                style: AppText.heading
                    .copyWith(color: AppColors.brand, fontSize: 20))
          ]),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _saving || !hasItems || selected == null
                  ? null
                  : () => _confirm(selected),
              child: Text(_saving
                  ? 'Saving…'
                  : signedIn
                      ? 'Save demo order'
                      : 'Sign in to save demo order'),
            ),
          ),
        ],
      ),
    );
  }
}
