# Flutter Weather

A simple, cross-platform weather app built with Flutter. It uses the free,
key-less [Open-Meteo](https://open-meteo.com/) APIs for city search (geocoding),
current conditions, and a 7-day forecast.

## Features

- City search with autocomplete suggestions (Open-Meteo geocoding)
- Current conditions: temperature, "feels like", humidity, and wind
- 7-day forecast with daily highs/lows and condition icons
- Pull-to-refresh and graceful loading / error states
- Material 3 UI, runs on web, Android, and iOS

## Getting started

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(stable channel, Dart 3.x).

```bash
flutter pub get

# Run on Chrome (web)
flutter run -d chrome

# Run on a connected device / emulator
flutter run
```

## Project structure

```
lib/
  main.dart                       # App entry + theme
  models/
    location.dart                 # Geocoding result model
    weather.dart                  # Current + daily forecast models
    weather_code.dart             # WMO code -> description / icon
  services/
    weather_service.dart          # Open-Meteo HTTP client
  screens/
    home_screen.dart              # Search + results UI
  widgets/
    current_weather_card.dart     # Hero current-conditions card
    daily_forecast_list.dart      # 7-day list
test/
  weather_service_test.dart       # Service + parsing unit tests
  widget_test.dart                # Widget tests (mocked HTTP)
```

## Development

```bash
flutter analyze   # static analysis
flutter test      # unit + widget tests
flutter build web # production web build
```

## Data source

Weather data by [Open-Meteo](https://open-meteo.com/) — free for
non-commercial use, no API key required.
