// lib/utils/settings_manager.dart
import 'package:shared_preferences/shared_preferences.dart';

class SettingsManager {
  static const _kShowHidden = 'show_hidden_files_folders';

  /// Returns **true** when the user wants hidden items to be displayed.
  static Future<bool> getShowHidden() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kShowHidden) ?? false; // default = hide hidden items
  }

  /// Stores the user’s choice.
  static Future<void> setShowHidden(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kShowHidden, value);
  }
}
