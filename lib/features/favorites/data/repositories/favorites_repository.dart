import 'package:shared_preferences/shared_preferences.dart';

abstract class FavoritesRepository {
  Future<Set<String>> getFavoriteIds();
  Future<void> toggleFavorite(String destinationId);
}

/// Simple local persistence for "saved" destinations (the heart icon on
/// destination cards / the detail screen). Swap for a Firestore
/// `users/{uid}/favorites` subcollection later if you want favorites to
/// sync across devices — same interface, no UI changes needed.
class LocalFavoritesRepository implements FavoritesRepository {
  static const _key = 'voyago_favorite_destination_ids';

  @override
  Future<Set<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const []).toSet();
  }

  @override
  Future<void> toggleFavorite(String destinationId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList(_key) ?? const []).toSet();
    if (current.contains(destinationId)) {
      current.remove(destinationId);
    } else {
      current.add(destinationId);
    }
    await prefs.setStringList(_key, current.toList());
  }
}
