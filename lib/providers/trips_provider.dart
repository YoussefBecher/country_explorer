import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

/// Voyages planifiés, sauvegardés sur l'appareil (PE-01, PE-02).
class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';
  List<Trip> _trips = [];

  List<Trip> get trips => List.unmodifiable(_trips);

  /// Appelé une seule fois au démarrage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    try {
      _trips = raw
          .map((s) => Trip.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _trips = []; // données illisibles : on repart de zéro, sans crash
    }
    notifyListeners();
  }

  Future<void> add(Trip trip) async {
    _trips = [trip, ..._trips];
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _trips = _trips.where((t) => t.id != id).toList();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _trips.map((t) => jsonEncode(t.toJson())).toList(),
    );
  }
}
