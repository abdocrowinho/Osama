// Stores the theme choice in the browser's local storage.
import 'package:osama_marble/core/storage/theme_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedThemeStore implements ThemeStore {
  const SharedThemeStore();

  static const _key = 'osama_theme_dark';

  @override
  Future<bool?> readDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key);
  }

  @override
  Future<void> writeDark(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
