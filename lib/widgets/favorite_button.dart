import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';

/// Bouton cœur réutilisable (carte Explore + écran Détail).
/// Un seul widget, un seul provider : les deux écrans restent synchronisés (SM-03).
class FavoriteButton extends StatelessWidget {
  final String code;
  const FavoriteButton({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    // select : ce bouton se reconstruit seulement si SON pays change (watch ciblé).
    final isFav = context
        .select<FavoritesProvider, bool>((p) => p.isFavorite(code));

    return IconButton(
      style: IconButton.styleFrom(backgroundColor: Colors.white70),
      visualDensity: VisualDensity.compact,
      tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
      icon: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? Colors.red : Colors.black54,
      ),
      // read : on agit, on n'écoute pas.
      onPressed: () => context.read<FavoritesProvider>().toggle(code),
    );
  }
}