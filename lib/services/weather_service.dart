import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'country_service.dart'; // pour AppException et ErrorType

/// Deuxième API, chaînée à partir des coordonnées du pays (DH-05).
class WeatherService {
  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<Weather> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lng&current_weather=true',
    );

    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw AppException(
          ErrorType.apiDown,
          'Weather service error (${response.statusCode}).',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final current = body['current_weather'];
      if (current is! Map<String, dynamic>) {
        throw const AppException(
            ErrorType.empty, 'No weather data available.');
      }
      return Weather.fromJson(current);
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const AppException(
          ErrorType.apiDown, 'The weather service took too long.');
    } on http.ClientException {
      throw const AppException(ErrorType.noInternet, 'No internet connection.');
    } on FormatException {
      throw const AppException(ErrorType.apiDown, 'Invalid weather response.');
    } catch (_) {
      throw const AppException(ErrorType.unknown, 'Something went wrong.');
    }
  }
}
