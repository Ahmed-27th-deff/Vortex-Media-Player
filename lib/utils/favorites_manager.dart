// lib/utils/favorites_manager.dart
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesManager {
  static const _kKey = 'favourite_paths';

  /// Returns a **Set** of the saved favourite absolute paths.
  static Future<Set<String>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kKey)?.toSet() ?? <String>{};
  }

  /// Returns true if the given absolute path is stored as a favourite.
  static Future<bool> isFavourite(String path) async {
    final all = await getAll();
    return all.contains(path);
  }

  /// Toggles the favourite status of the given path.
  /// Returns the new status (true = now favourite, false = removed).
  static Future<bool> toggle(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final Set<String> current = prefs.getStringList(_kKey)?.toSet() ?? <String>{};

    final bool newState;
    if (current.contains(path)) {
      current.remove(path);
      newState = false;
    } else {
      current.add(path);
      newState = true;
    }

    await prefs.setStringList(_kKey, current.toList());
    return newState;
  }
}
