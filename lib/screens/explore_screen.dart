import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import 'detail_screen.dart';

/// Écran Explore : tout l'état vient du CountryProvider.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          _Filters(provider: provider),
          Expanded(child: _Body(provider: provider)),
        ],
      ),
    );
  }
}

/// Barre de recherche + filtre par région + tri.
class _Filters extends StatelessWidget {
  final CountryProvider provider;
  const _Filters({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: [
          TextField(
            onChanged: provider.setQuery, // filtre à chaque lettre
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search a country',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<String?>(
                value: provider.region,
                hint: const Text('All regions'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All regions'),
                  ),
                  ...provider.regions.map(
                        (r) => DropdownMenuItem<String?>(value: r, child: Text(r)),
                  ),
                ],
                onChanged: provider.setRegion,
              ),
              SegmentedButton<SortOption>(
                segments: const [
                  ButtonSegment(value: SortOption.name, label: Text('Name')),
                  ButtonSegment(
                    value: SortOption.population,
                    label: Text('Population'),
                  ),
                ],
                selected: {provider.sort},
                onSelectionChanged: (s) => provider.setSort(s.first),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final CountryProvider provider;
  const _Body({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading && !provider.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && !provider.hasData) {
      return ErrorView(
        message: provider.error!.message,
        onRetry: provider.error!.canRetry ? provider.load : null,
      );
    }

    final countries = provider.countries;

    return RefreshIndicator(
      onRefresh: provider.load, // pull to refresh (MS-04)
      child: countries.isEmpty
          ? ListView(
        children: const [
          SizedBox(height: 120),
          Center(child: Text('No countries found.')),
        ],
      )
          : GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 0.95,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: countries.length,
        itemBuilder: (context, i) {
          final c = countries[i];
          final tag = 'flag-${c.name}'; // même tag carte + détail
          return CountryCard(
            key: ValueKey(c.name),
            country: c,
            heroTag: tag,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(country: c, heroTag: tag),
              ),
            ),
          );
        },
      ),
    );
  }
}