/// Modèle d'un pays, construit à partir de la réponse REST Countries v5.
class Country {
  final String name;
  final String code; // alpha_2 (ex: TN)
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final String currencyCode;
  final double? lat;
  final double? lng;
  final double area; // km²

  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.currencyCode,
    required this.lat,
    required this.lng,
    required this.area,
  });

  /// Identifiant unique : le code pays, ou le nom s'il n'en a pas
  /// (Abkhazia, Somaliland... n'ont pas de code alpha_2).
  String get id => code.isNotEmpty ? code : name;

  /// Les champs peuvent manquer (ex: pays sans capitale) : on met des
  /// valeurs par défaut pour éviter tout crash (PS-02).
  factory Country.fromJson(Map<String, dynamic> json) {
    final capitals = json['capitals'] as List?;
    final currencies = json['currencies'] as List?;
    final coords = json['coordinates'] as Map<String, dynamic>?;

    return Country(
      name: json['names']?['common'] ?? 'Unknown',
      code: json['codes']?['alpha_2'] ?? '',
      flagUrl: json['flag']?['url_png'] ?? '',
      capital: (capitals != null && capitals.isNotEmpty)
          ? (capitals[0]['name'] ?? '—')
          : '—',
      region: json['region'] ?? 'Other',
      population: (json['population'] as num?)?.toInt() ?? 0,
      currencyCode: (currencies != null && currencies.isNotEmpty)
          ? (currencies[0]['code'] ?? '')
          : '',
      lat: (coords?['lat'] as num?)?.toDouble(),
      lng: (coords?['lng'] as num?)?.toDouble(),
      area: (json['area']?['kilometers'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Utile plus tard pour le cache hors ligne et les tests.
  Map<String, dynamic> toJson() => {
    'names': {'common': name},
    'codes': {'alpha_2': code},
    'flag': {'url_png': flagUrl},
    'capitals': [
      {'name': capital}
    ],
    'region': region,
    'population': population,
    'currencies': [
      {'code': currencyCode}
    ],
    'coordinates': {'lat': lat, 'lng': lng},
    'area': {'kilometers': area},
  };
}