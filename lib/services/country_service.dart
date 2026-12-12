import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';

/// Types d'erreurs affichables à l'utilisateur (DH-03).
enum ErrorType { noInternet, apiDown, empty, invalidKey, quota, unknown }

class AppException implements Exception {
  final ErrorType type;
  final String message;
  const AppException(this.type, this.message);

  /// Retry seulement si ça peut réussir en réessayant :
  /// réseau, serveur en panne, résultat vide.
  /// Jamais pour 401/403 (clé), 429 (quota) ou 4xx (ta requête est fausse).
  bool get canRetry =>
      type == ErrorType.noInternet ||
          type == ErrorType.apiDown ||
          type == ErrorType.empty;

  @override
  String toString() => message;
}

class CountryService {
  // La clé n'est JAMAIS écrite dans le code :
  // flutter run --dart-define-from-file=env.json
  static const String _apiKey = String.fromEnvironment('RC_API_KEY');

  static const String _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,'
      'population,currencies,coordinates,area.kilometers';

  final http.Client _client;
  CountryService({http.Client? client}) : _client = client ?? http.Client();

  /// Charge tous les pays (~250) en pages de 100 : offset 0, 100, 200.
  Future<List<Country>> fetchCountries() async {
    if (_apiKey.isEmpty) {
      throw const AppException(ErrorType.invalidKey,
          'API key missing. Run with --dart-define-from-file=env.json');
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    // offset < 300 : garde-fou, au plus 3 requêtes (quota de 1000/mois).
    while (more && offset < 300) {
      final data = await _fetchPage(offset);
      final objects = (data['objects'] as List?) ?? [];
      countries.addAll(
        objects.map((e) => Country.fromJson(e as Map<String, dynamic>)),
      );
      more = data['meta']?['more'] == true;
      offset += 100;
    }

    if (countries.isEmpty) {
      throw const AppException(ErrorType.empty, 'No countries found.');
    }
    return countries;
  }

  Future<Map<String, dynamic>> _fetchPage(int offset) async {
    final uri = Uri.https('api.restcountries.com', '/countries/v5', {
      'limit': '100',
      'offset': '$offset',
      'response_fields': _fields,
    });

    try {
      final response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $_apiKey'})
          .timeout(const Duration(seconds: 15));

      switch (response.statusCode) {
        case 200:
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          final data = body['data'];
          if (data is! Map<String, dynamic>) {
            // L'ancienne v3.1 renvoie 200 avec un message d'erreur.
            throw const AppException(
                ErrorType.apiDown, 'Unexpected API response.');
          }
          return data;
        case 401:
        case 403:
          throw const AppException(ErrorType.invalidKey, 'Invalid API key.');
        case 429:
          throw const AppException(ErrorType.quota, 'Monthly quota reached.');
        case >= 500:
          throw AppException(
              ErrorType.apiDown, 'Server error (${response.statusCode}).');
        default:
        // Autre 4xx : notre requête est mauvaise, pas de Retry.
          throw AppException(
              ErrorType.unknown, 'Request error (${response.statusCode}).');
      }
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const AppException(ErrorType.apiDown, 'The API took too long.');
    } on http.ClientException {
      throw const AppException(ErrorType.noInternet, 'No internet connection.');
    } on FormatException {
      throw const AppException(ErrorType.apiDown, 'Invalid API response.');
    } catch (_) {
      throw const AppException(ErrorType.unknown, 'Something went wrong.');
    }
  }
}