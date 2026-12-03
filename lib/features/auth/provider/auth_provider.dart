import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/auth_user.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthUser?>((ref) {
  return AuthNotifier(
      ref.watch(preferencesProvider), ref.read(shoppingStoreProvider.notifier));
});

class AuthNotifier extends StateNotifier<AuthUser?> {
  final SharedPreferences _prefs;
  final ShoppingStore _shop;
  static const _prefix = 'account.v1.';
  static const _deleting = 'deletion pending';
  static final _kdf = Pbkdf2.hmacSha256(iterations: 600000, bits: 256);
  Future<void> _pending = Future.value();

  AuthNotifier(this._prefs, this._shop) : super(null) {
    _pending = _resumeDeletions().catchError((Object _) {});
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _resumeDeletions() async {
    for (final key
        in _prefs.getKeys().where((key) => key.startsWith(_prefix))) {
      if (_prefs.getString(key) == _deleting) await _finishDeletion(key);
    }
  }

  Future<void> _finishDeletion(String key) async {
    await _shop.removeAccountData(key.substring(_prefix.length));
    try {
      if (!await _prefs.remove(key)) {
        throw StateError('Could not remove account.');
      }
    } catch (_) {
      await _prefs.reload();
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> _account(String email) async {
    final key = '$_prefix$email';
    final record = _prefs.getString(key);
    if (record == _deleting) {
      await _finishDeletion(key);
      return null;
    }
    return record == null ? null : jsonDecode(record) as Map<String, dynamic>;
  }

  Future<List<int>> _verifier(String password, List<int> salt) async {
    final key =
        await _kdf.deriveKeyFromPassword(password: password, nonce: salt);
    return key.extractBytes();
  }

  Future<bool> _matches(Map<String, dynamic> account, String password) async {
    final actual =
        await _verifier(password, base64Decode(account['salt'] as String));
    return Mac(actual) == Mac(base64Decode(account['verifier'] as String));
  }

  Future<void> _saveAccount(String email, String name, String password) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final verifier = await _verifier(password, salt);
    await savePreference(
        _prefs,
        '$_prefix$email',
        jsonEncode({
          'name': name,
          'salt': base64Encode(salt),
          'verifier': base64Encode(verifier),
        }));
  }

  Future<bool> signIn({required String email, required String password}) =>
      _serialize(() async {
        final normalized = email.trim().toLowerCase();
        final account = await _account(normalized);
        if (account == null || !await _matches(account, password)) return false;
        state = AuthUser(name: account['name'] as String, email: normalized);
        return true;
      });

  Future<bool> register(
          {required String name,
          required String email,
          required String password}) =>
      _serialize(() async {
        final normalized = email.trim().toLowerCase();
        if (name.trim().isEmpty || normalized.isEmpty || password.length < 6) {
          return false;
        }
        if (await _account(normalized) != null) return false;
        await _saveAccount(normalized, name.trim(), password);
        state = AuthUser(name: name.trim(), email: normalized);
        return true;
      });

  Future<bool> changePassword(String currentPassword, String newPassword) {
    final user = state;
    return _serialize(() async {
      if (user == null || state != user || newPassword.length < 6) return false;
      final account = await _account(user.email);
      if (account == null ||
          !await _matches(account, currentPassword) ||
          state != user) {
        return false;
      }
      await _saveAccount(user.email, user.name, newPassword);
      return true;
    });
  }

  Future<bool> deleteAccount(String password) {
    final user = state;
    return _serialize(() async {
      if (user == null || state != user) return false;
      final account = await _account(user.email);
      if (account == null ||
          !await _matches(account, password) ||
          state != user) {
        return false;
      }
      final key = '$_prefix${user.email}';
      // Keep the email reserved until its private data has been removed. If the
      // app closes between writes, startup or the next login finishes removal.
      await savePreference(_prefs, key, _deleting);
      state = null;
      await _finishDeletion(key);
      return true;
    });
  }

  void signOut() => state = null;
}
