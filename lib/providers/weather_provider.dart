import 'package:flutter/foundation.dart';

import '../models/weather.dart';
import '../services/country_service.dart';
import '../services/weather_service.dart';

/// État de la météo d'UN pays : créé à l'ouverture de l'écran Détail.
class WeatherProvider extends ChangeNotifier {
  final WeatherService _service;

  WeatherProvider({WeatherService? service})
      : _service = service ?? WeatherService();

  Weather? _weather;
  bool _loading = false;
  AppException? _error;

  Weather? get weather => _weather;
  bool get isLoading => _loading;
  AppException? get error => _error;

  Future<void> load(double? lat, double? lng) async {
    if (lat == null || lng == null) {
      _error = const AppException(
          ErrorType.empty, 'No coordinates for this country.');
      notifyListeners();
      return;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await _service.fetchWeather(lat, lng);
    } on AppException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
