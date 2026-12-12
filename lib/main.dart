import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tous les providers globaux, tout en haut de l'arbre (SM-02).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CountryProvider()..load()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(create: (_) => TripsProvider()..load()),
      ],
      child: MaterialApp(
        title: 'Country Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: const HomeScreen(),
      ),
    );
  }
}