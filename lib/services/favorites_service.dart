import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';

class FavoritesService extends ChangeNotifier {
  static const String _storageKey = 'favorite_quote_ids';
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  final Set<int> _favoriteIds = <int>{};
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);
  int get count => _favoriteIds.length;

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_storageKey);
      if (savedList != null) {
        _favoriteIds.clear();
        for (final item in savedList) {
          final parsed = int.tryParse(item);
          if (parsed != null) {
            _favoriteIds.add(parsed);
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  bool isFavorite(int quoteId) {
    return _favoriteIds.contains(quoteId);
  }

  Future<bool> toggleFavorite(Quote quote) async {
    final bool willBeFavorite = !_favoriteIds.contains(quote.id);
    if (willBeFavorite) {
      _favoriteIds.add(quote.id);
    } else {
      _favoriteIds.remove(quote.id);
    }
    await _saveToStorage();
    notifyListeners();
    return willBeFavorite;
  }

  Future<void> addFavorite(Quote quote) async {
    if (!_favoriteIds.contains(quote.id)) {
      _favoriteIds.add(quote.id);
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> removeFavorite(int quoteId) async {
    if (_favoriteIds.contains(quoteId)) {
      _favoriteIds.remove(quoteId);
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> clearAllFavorites() async {
    _favoriteIds.clear();
    await _saveToStorage();
    notifyListeners();
  }

  List<Quote> getFavoriteQuotes(List<Quote> allQuotes) {
    return allQuotes.where((q) => _favoriteIds.contains(q.id)).toList();
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stringList = _favoriteIds.map((id) => id.toString()).toList();
      await prefs.setStringList(_storageKey, stringList);
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }
}
