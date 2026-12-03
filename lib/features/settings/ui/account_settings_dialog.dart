import 'package:ecommerce_app/core/localization/app_localizations.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccountSettingsDialog extends ConsumerStatefulWidget {
  final bool deleting;
  final String email;
  const AccountSettingsDialog(
      {super.key, required this.deleting, required this.email});
  @override
  ConsumerState<AccountSettingsDialog> createState() =>
      _AccountSettingsDialogState();
}

class _AccountSettingsDialogState extends ConsumerState<AccountSettingsDialog> {
  final _form = GlobalKey<FormState>();
  String _current = '';
  String _next = '';
  bool _saving = false;
  String? _error;

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final labels = AppLocalizations.of(context)!;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final auth = ref.read(authProvider.notifier);
      final ok = widget.deleting
          ? await auth.deleteAccount(_current)
          : await auth.changePassword(_current, _next);
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          _saving = false;
          _error = labels.incorrectPassword;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = labels.accountSaveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context)!;
    final title =
        widget.deleting ? labels.deleteAccount : labels.changePassword;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (widget.deleting) ...[
                Text(labels.deleteAccountPrompt(widget.email)),
                const SizedBox(height: 16)
              ],
              TextFormField(
                decoration: InputDecoration(labelText: labels.currentPassword),
                obscureText: true,
                enabled: !_saving,
                onChanged: (v) => _current = v,
                validator: (v) =>
                    (v ?? '').isEmpty ? labels.enterPassword : null,
              ),
              if (!widget.deleting) ...[
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(labelText: labels.newPassword),
                  obscureText: true,
                  enabled: !_saving,
                  onChanged: (v) => _next = v,
                  validator: (v) =>
                      (v ?? '').length < 6 ? labels.passwordTooShort : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration:
                      InputDecoration(labelText: labels.confirmNewPassword),
                  obscureText: true,
                  enabled: !_saving,
                  validator: (v) => v != _next ? labels.passwordMismatch : null,
                ),
              ],
              if (_error != null)
                Text(_error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
            ])),
        actions: [
          TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(
              onPressed: _saving ? null : _submit,
              style: widget.deleting
                  ? FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error)
                  : null,
              child: Text(title)),
        ],
      ),
    );
  }
}
