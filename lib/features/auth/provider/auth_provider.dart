import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/auth_user.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthUser?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AuthUser?> {
  AuthNotifier() : super(null);

  Future<bool> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.trim().isEmpty) return false;
    state = AuthUser(name: email.split('@').first, email: email.trim());
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
      return false;
    }
    state = AuthUser(name: name.trim(), email: email.trim());
    return true;
  }

  void signOut() => state = null;
}
