import 'package:flutter/material.dart';

import '../models/country.dart';
import 'favorite_button.dart';

/// Carte réutilisable : drapeau, nom, capitale, cœur favori.
class CountryCard extends StatelessWidget {
  final Country country;
  final VoidCallback? onTap;
  final String? heroTag; // null = pas d'animation Hero
  final bool showFavorite;

  const CountryCard({
    super.key,
    required this.country,
    this.onTap,
    this.heroTag,
    this.showFavorite = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget flag = country.flagUrl.isEmpty
        ? const Center(child: Icon(Icons.flag_outlined, size: 40))
        : Image.network(
      country.flagUrl,
      key: ValueKey(country.flagUrl),
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (_, _, _) =>
      const Center(child: Icon(Icons.flag_outlined, size: 40)),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  heroTag != null ? Hero(tag: heroTag!, child: flag) : flag,
                  if (showFavorite)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: FavoriteButton(code: country.id),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    country.capital,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}