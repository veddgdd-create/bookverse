import 'package:hive/hive.dart';

class LocalStore {
  LocalStore({
    required this.favoritesBox,
    required this.libraryBox,
    required this.cacheBox,
    required this.settingsBox,
    required this.searchesBox,
  });

  final Box<Map> favoritesBox;
  final Box<Map> libraryBox;
  final Box cacheBox;
  final Box settingsBox;
  final Box<String> searchesBox;

  List<Map<String, dynamic>> get favorites => favoritesBox.values
      .map((item) => Map<String, dynamic>.from(item))
      .toList();

  List<Map<String, dynamic>> get library =>
      libraryBox.values.map((item) => Map<String, dynamic>.from(item)).toList();

  bool isFavorite(String id) => favoritesBox.containsKey(id);

  bool isSaved(String id) => libraryBox.containsKey(id);

  Future<void> toggleFavorite(Map<String, dynamic> book) async {
    final id = book['id'] as String;
    if (favoritesBox.containsKey(id)) {
      await favoritesBox.delete(id);
    } else {
      await favoritesBox.put(id, book);
    }
  }

  Future<void> toggleSaved(Map<String, dynamic> book) async {
    final id = book['id'] as String;
    if (libraryBox.containsKey(id)) {
      await libraryBox.delete(id);
    } else {
      await libraryBox.put(id, book);
    }
  }

  Future<void> putCache(String key, Object value) async {
    await cacheBox.put(key, {
      'createdAt': DateTime.now().toIso8601String(),
      'value': value,
    });
  }

  Object? getFreshCache(
    String key, {
    Duration maxAge = const Duration(hours: 12),
  }) {
    final cached = cacheBox.get(key);
    if (cached is! Map) return null;
    final createdAt = DateTime.tryParse('${cached['createdAt']}');
    if (createdAt == null || DateTime.now().difference(createdAt) > maxAge) {
      return null;
    }
    return cached['value'];
  }

  List<String> get recentSearches =>
      searchesBox.values.toList().reversed.toList();

  Future<void> rememberSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    final duplicateKey = searchesBox.keys.cast<dynamic>().firstWhere(
      (key) => searchesBox.get(key)?.toLowerCase() == normalized.toLowerCase(),
      orElse: () => null,
    );
    if (duplicateKey != null) await searchesBox.delete(duplicateKey);
    await searchesBox.add(normalized);
    while (searchesBox.length > 12) {
      await searchesBox.deleteAt(0);
    }
  }

  T setting<T>(String key, T fallback) {
    final value = settingsBox.get(key);
    return value is T ? value : fallback;
  }

  Future<void> setSetting(String key, Object value) =>
      settingsBox.put(key, value);
}
