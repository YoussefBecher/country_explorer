# Country Explorer

A Flutter app to explore countries, check their weather and plan trips.
Individual project — built solo, every file explained in the defense.

## Screenshots

> Replace each line with a real screenshot (put images in `docs/` and link them).

| Explore | Detail + weather | My Trips |
|---|---|---|
| ![Explore](docs/explore.png) | ![Detail](docs/detail.png) | ![My Trips](docs/trips.png) |

## Features

- **Explore**: grid of ~250 countries (flag, name, capital), live search, filter by region, sort by name or population, pull to refresh
- **Detail**: country info (capital, region, population, area, currency) + current weather, Hero animation on the flag
- **Favorites**: heart button on cards and on the detail screen, synced everywhere instantly
- **My Trips**: favorites list + trip planner (destination, dates, notes)
- **Persistence**: favorites and trips survive an app restart (`shared_preferences`)
- **Error handling**: no internet, API down, empty result, invalid key, quota reached — each with a clear message and a Retry button when retrying makes sense

## APIs used

| API | Use | Key needed |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Country list (mandatory) | Yes (free) |
| [Open-Meteo](https://open-meteo.com) | Current weather, chained from the country's `lat/lng` | No |

## How to run

1. Create a free account on restcountries.com and copy your API key.
2. If you run on Chrome, add `localhost` to the key's allowed origins (API Keys page).
3. Clone and run — **the key is passed at launch, never committed**:

```bash
git clone https://github.com/YoussefBecher/country_explorer.git
cd country_explorer
flutter pub get
flutter run --dart-define=RC_API_KEY=your_key
```

Add `-d chrome`, `-d windows` or an Android device id as needed.
The key is read in code with `const String.fromEnvironment('RC_API_KEY')`.

## Project structure

```
lib/
├── main.dart              providers registered at the top of the tree
├── models/                Country, Weather, Trip (fromJson / toJson)
├── services/              all HTTP code (CountryService, WeatherService)
├── providers/             CountryProvider, FavoritesProvider, TripsProvider, WeatherProvider
├── screens/               HomeScreen, ExploreScreen, DetailScreen, MyTripsScreen
└── widgets/               CountryCard, FavoriteButton, ErrorView, TripForm
```

## State management

Provider. `CountryProvider`, `FavoritesProvider` and `TripsProvider` are global
(registered in `main.dart`). `WeatherProvider` lives only as long as the detail
screen. No HTTP call is made inside a `build()` method.

## My personal twist

> TO COMPLETE: name the twist chosen with the teacher (e.g. Compare), what it
> adds, and where the code is (files).

## Tests

> TO COMPLETE if you add the unit tests: `flutter test`.

## AI usage

See [AI_LOG.md](AI_LOG.md).
