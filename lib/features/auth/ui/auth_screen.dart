import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/app/theme/theme.dart';
import '../provider/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registering = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final notifier = ref.read(authProvider.notifier);
    try {
      final success = _registering
          ? await notifier.register(
              name: _emailController.text.split('@').first,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await notifier.signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      if (success) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _error = _registering
            ? 'An account with this email already exists on this device.'
            : 'The email or password does not match a local account.');
      }
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Could not open local account storage. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/branding/store-logo.png',
                        width: 46,
                        height: 46,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(_registering ? 'Create your account' : 'Welcome back',
                        style: AppText.heading
                            .copyWith(fontSize: 28, color: colors.ink)),
                    const SizedBox(height: 8),
                    Text('Your demo account is stored on this device.',
                        style: AppText.body.copyWith(color: colors.muted)),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined)),
                      validator: (value) =>
                          value == null || !value.contains('@')
                              ? 'Enter a valid email'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline)),
                      validator: (value) => value == null || value.length < 6
                          ? 'Use at least 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            child: Text(_loading
                                ? 'Please wait...'
                                : _registering
                                    ? 'Create account'
                                    : 'Sign in'))),
                    if (_error != null)
                      Text(_error!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() {
                                  _registering = !_registering;
                                  _error = null;
                                }),
                        child: Text(_registering
                            ? 'Already have an account? Sign in'
                            : 'New here? Create an account')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Offline accounts do not support email password resets.',
                style: AppText.body),
          ],
        ),
      ),
    );
  }
}
