import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('Initialize preferences before starting the app.'),
);

Future<void> savePreference(
    SharedPreferences prefs, String key, String value) async {
  try {
    if (!await prefs.setString(key, value)) {
      throw StateError('Could not save local data.');
    }
  } catch (_) {
    // SharedPreferences updates its cache before writing to the platform store.
    await prefs.reload();
    rethrow;
  }
}
