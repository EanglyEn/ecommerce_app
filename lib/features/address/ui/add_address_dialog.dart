import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/address_provider.dart';

class AddAddressDialog extends ConsumerStatefulWidget {
  const AddAddressDialog({super.key});
  @override
  ConsumerState<AddAddressDialog> createState() => _AddAddressDialogState();
}

class _AddAddressDialogState extends ConsumerState<AddAddressDialog> {
  final _form = GlobalKey<FormState>();
  String _label = '';
  String _address = '';
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(addressControllerProvider).add(_label, _address);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save your address. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add new address'),
        scrollable: true,
        content: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Address label', hintText: 'Home or office'),
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                onChanged: (value) => _label = value,
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter an address label.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Full address'),
                enabled: !_saving,
                minLines: 2,
                maxLines: 4,
                onChanged: (value) => _address = value,
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter a full address.'
                    : null,
              ),
              if (_error != null)
                Text(_error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
            ])),
        actions: [
          TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save address')),
        ],
      );
}
