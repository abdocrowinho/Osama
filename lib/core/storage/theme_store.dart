// Remembers the visitor's theme choice between visits.
abstract interface class ThemeStore {
  Future<bool?> readDark();
  Future<void> writeDark(bool value);
}
