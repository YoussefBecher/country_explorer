import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favoris : un Set de codes pays (ex: 'TN'), sauvegardé sur l'appareil.
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites';
  final Set<String> _codes = {};

  Set<String> get codes => Set.unmodifiable(_codes);
  int get count => _codes.length;
  bool isFavorite(String code) => _codes.contains(code);

  /// Appelé une seule fois au démarrage (PE-02).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _codes.addAll(prefs.getStringList(_key) ?? []);
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    _codes.contains(code) ? _codes.remove(code) : _codes.add(code);
    notifyListeners(); // l'interface réagit tout de suite
    await _save(); // puis on écrit sur le disque
  }

  Future<void> clear() async {
    _codes.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _codes.toList());
  }
}