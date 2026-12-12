/// Météo actuelle renvoyée par Open-Meteo (champ "current_weather").
class Weather {
  final double temperature; // °C
  final double windSpeed; // km/h
  final int weatherCode;
  final bool isDay;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0,
      windSpeed: (json['windspeed'] as num?)?.toDouble() ?? 0,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? 0,
      isDay: json['is_day'] == 1,
    );
  }

  /// Description lisible à partir du code météo WMO.
  String get description {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode <= 3) return 'Partly cloudy';
    if (weatherCode == 45 || weatherCode == 48) return 'Fog';
    if (weatherCode >= 51 && weatherCode <= 57) return 'Drizzle';
    if (weatherCode >= 61 && weatherCode <= 67) return 'Rain';
    if (weatherCode >= 71 && weatherCode <= 77) return 'Snow';
    if (weatherCode >= 80 && weatherCode <= 82) return 'Rain showers';
    if (weatherCode >= 95) return 'Thunderstorm';
    return 'Unknown';
  }
}
