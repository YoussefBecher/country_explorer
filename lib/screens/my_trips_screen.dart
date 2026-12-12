import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/country_card.dart';
import 'detail_screen.dart';

/// Écran My Trips : favoris + voyages planifiés.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountryProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final trips = context.watch<TripsProvider>();

    final favCountries = countries.all
        .where((c) => favorites.isFavorite(c.id))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('Favorites', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (favCountries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No favorites yet. Tap the heart on a country.'),
            )
          else
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favCountries.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final c = favCountries[i];
                  return SizedBox(
                    width: 160,
                    child: CountryCard(
                      key: ValueKey('fav-${c.name}'),
                      country: c,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(country: c),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Text('Trips', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (trips.trips.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No trips yet. Open a country and plan one.'),
            )
          else
            ...trips.trips.map(
              (t) => Card(
                child: ListTile(
                  leading: const Icon(Icons.flight_takeoff),
                  title: Text(t.destination),
                  subtitle: Text(
                    t.notes.isEmpty ? t.dateRange : '${t.dateRange}\n${t.notes}',
                  ),
                  isThreeLine: t.notes.isNotEmpty,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => trips.remove(t.id),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
