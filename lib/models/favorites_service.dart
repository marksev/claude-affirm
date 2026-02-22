import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _key = 'favorites';
  static FavoritesService? _instance;
  static SharedPreferences? _prefs;

  FavoritesService._();

  static Future<FavoritesService> getInstance() async {
    _instance ??= FavoritesService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  List<String> getFavorites() {
    return _prefs?.getStringList(_key) ?? [];
  }

  bool isFavorite(String categoryId, int index) {
    final key = '${categoryId}_$index';
    return getFavorites().contains(key);
  }

  Future<void> toggleFavorite(String categoryId, int index) async {
    final key = '${categoryId}_$index';
    final favorites = getFavorites();
    if (favorites.contains(key)) {
      favorites.remove(key);
    } else {
      favorites.add(key);
    }
    await _prefs?.setStringList(_key, favorites);
  }

  Future<void> removeFavorite(String categoryId, int index) async {
    final key = '${categoryId}_$index';
    final favorites = getFavorites();
    favorites.remove(key);
    await _prefs?.setStringList(_key, favorites);
  }
}
