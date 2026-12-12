import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/country_service.dart';

enum SortOption { name, population }

/// Gère la liste des pays, le chargement, les erreurs,
/// la recherche, le filtre par région et le tri.
class CountryProvider extends ChangeNotifier {
  final CountryService _service;

  CountryProvider({CountryService? service})
      : _service = service ?? CountryService();

  List<Country> _all = [];
  bool _loading = false;
  AppException? _error;

  String _query = '';
  String? _region; // null = toutes les régions
  SortOption _sort = SortOption.name;

  // --- Lecture de l'état ---
  bool get isLoading => _loading;
  AppException? get error => _error;
  bool get hasData => _all.isNotEmpty;
  String? get region => _region;
  SortOption get sort => _sort;

  /// Tous les pays, sans filtre (utile pour la liste des favoris).
  List<Country> get all => List.unmodifiable(_all);

  /// Liste des régions disponibles pour le filtre.
  List<String> get regions {
    final set = _all.map((c) => c.region).toSet().toList();
    set.sort();
    return set;
  }

  /// Liste affichée : recherche + filtre + tri appliqués.
  List<Country> get countries {
    final q = _query.toLowerCase();
    final list = _all.where((c) {
      final matchesQuery = c.name.toLowerCase().contains(q);
      final matchesRegion = _region == null || c.region == _region;
      return matchesQuery && matchesRegion;
    }).toList();

    switch (_sort) {
      case SortOption.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.population:
        list.sort((a, b) => b.population.compareTo(a.population));
    }
    return list;
  }

  // --- Actions ---

  /// Charge (ou recharge) les pays. Sert aussi au pull to refresh.
  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _all = await _service.fetchCountries();
    } on AppException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String? value) {
    _region = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    _sort = value;
    notifyListeners();
  }
}