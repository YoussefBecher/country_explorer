import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/weather_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/favorite_button.dart';
import '../widgets/trip_form.dart';

/// Écran Détail : infos du pays + météo (2e API) + favori + voyage.
class DetailScreen extends StatelessWidget {
  final Country country;
  final String? heroTag; // même tag que sur la carte, ou null
  const DetailScreen({super.key, required this.country, this.heroTag});

  @override
  Widget build(BuildContext context) {
    // Le WeatherProvider vit uniquement le temps de cet écran.
    return ChangeNotifierProvider(
      create: (_) => WeatherProvider()..load(country.lat, country.lng),
      child: Scaffold(
        appBar: AppBar(
          title: Text(country.name), // flèche retour automatique
          actions: [
            // Même widget que sur la carte : synchronisé automatiquement (SM-03).
            FavoriteButton(code: country.id),
            const SizedBox(width: 8),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Flag(country: country, heroTag: heroTag),
                const SizedBox(height: 16),
                _InfoCard(country: country),
                const SizedBox(height: 16),
                _WeatherCard(country: country),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => showTripForm(context, country),
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Plan a trip'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  final Country country;
  final String? heroTag;
  const _Flag({required this.country, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final flag = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 3 / 2,
        child: country.flagUrl.isEmpty
            ? const Center(child: Icon(Icons.flag_outlined, size: 64))
            : Image.network(
          country.flagUrl,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.flag_outlined, size: 64)),
        ),
      ),
    );
    return heroTag == null ? flag : Hero(tag: heroTag!, child: flag);
  }
}

class _InfoCard extends StatelessWidget {
  final Country country;
  const _InfoCard({required this.country});

  String _format(num n) => n.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ' ',
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _row(Icons.location_city, 'Capital', country.capital),
          _row(Icons.public, 'Region', country.region),
          _row(Icons.people, 'Population', _format(country.population)),
          _row(Icons.square_foot, 'Area', '${_format(country.area)} km²'),
          _row(
            Icons.attach_money,
            'Currency',
            country.currencyCode.isEmpty ? '—' : country.currencyCode,
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => ListTile(
    dense: true,
    leading: Icon(icon),
    title: Text(label),
    trailing: Text(value),
  );
}

class _WeatherCard extends StatelessWidget {
  final Country country;
  const _WeatherCard({required this.country});

  IconData _icon(int code, bool isDay) {
    if (code == 0) return isDay ? Icons.wb_sunny : Icons.nightlight_round;
    if (code <= 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm;
    return Icons.grain; // pluie / bruine
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _content(context, provider),
      ),
    );
  }

  Widget _content(BuildContext context, WeatherProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return ErrorView(
        message: provider.error!.message,
        onRetry: () => provider.load(country.lat, country.lng),
      );
    }
    final w = provider.weather;
    if (w == null) return const SizedBox.shrink();

    return Row(
      children: [
        Icon(_icon(w.weatherCode, w.isDay), size: 48),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${w.temperature.round()}°C',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(w.description),
              Text('Wind: ${w.windSpeed.round()} km/h'),
            ],
          ),
        ),
      ],
    );
  }
}