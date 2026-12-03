import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/address/model/address.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addressListProvider = Provider<List<Address>>((ref) {
  final email = ref.watch(authProvider)?.email;
  return ref.watch(
          shoppingStoreProvider.select((data) => data.addresses[email])) ??
      const [];
});

final addressControllerProvider =
    Provider<AddressController>(AddressController.new);

class AddressController {
  final Ref _ref;
  const AddressController(this._ref);

  Future<void> add(String label, String fullAddress) {
    final account = _ref.read(authProvider);
    if (account == null) throw StateError('Sign in to save an address.');
    if (label.trim().isEmpty || fullAddress.trim().isEmpty) {
      throw ArgumentError('Enter a label and a full address.');
    }
    return _ref.read(shoppingStoreProvider.notifier).update((data) {
      if (_ref.read(authProvider) != account) {
        throw StateError('Account changed.');
      }
      final saved = data.addresses[account.email] ?? const [];
      final address = Address(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: label.trim(),
        fullAddress: fullAddress.trim(),
        isDefault: saved.isEmpty,
      );
      return data.copyWith(addresses: {
        ...data.addresses,
        account.email: [...saved, address]
      });
    });
  }
}
