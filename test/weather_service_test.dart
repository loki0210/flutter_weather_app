import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_weather_app/models/location.dart';
import 'package:flutter_weather_app/models/weather_code.dart';
import 'package:flutter_weather_app/services/weather_service.dart';

void main() {
  group('WeatherService', () {
    test('searchLocations parses geocoding results', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'geocoding-api.open-meteo.com');
        expect(request.url.queryParameters['name'], 'Paris');
        return http.Response(
          jsonEncode({
            'results': [
              {
                'name': 'Paris',
                'latitude': 48.85,
                'longitude': 2.35,
                'country': 'France',
                'admin1': 'Île-de-France',
              }
            ]
          }),
          200,
        );
      });

      final service = WeatherService(client: client);
      final results = await service.searchLocations('Paris');

      expect(results, hasLength(1));
      expect(results.first.name, 'Paris');
      expect(results.first.displayName, 'Paris, Île-de-France, France');
    });

    test('searchLocations returns empty list when no results', () async {
      final client = MockClient((_) async => http.Response('{}', 200));
      final service = WeatherService(client: client);
      expect(await service.searchLocations('zzzzz'), isEmpty);
    });

    test('fetchForecast parses current and daily data', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        return http.Response(
          jsonEncode({
            'current_units': {
              'temperature_2m': '°C',
              'wind_speed_10m': 'km/h',
            },
            'current': {
              'time': '2026-06-02T01:00',
              'temperature_2m': 18.4,
              'relative_humidity_2m': 72,
              'apparent_temperature': 17.1,
              'weather_code': 3,
              'wind_speed_10m': 11.2,
            },
            'daily': {
              'time': ['2026-06-02', '2026-06-03'],
              'weather_code': [3, 61],
              'temperature_2m_max': [21.0, 19.5],
              'temperature_2m_min': [12.0, 11.0],
            },
          }),
          200,
        );
      });

      final service = WeatherService(client: client);
      final forecast = await service.fetchForecast(
        const Location(name: 'Paris', latitude: 48.85, longitude: 2.35),
      );

      expect(forecast.current.temperature, 18.4);
      expect(forecast.current.humidity, 72);
      expect(forecast.current.weatherCode, 3);
      expect(forecast.daily, hasLength(2));
      expect(forecast.daily.first.tempMax, 21.0);
      expect(forecast.daily[1].weatherCode, 61);
    });

    test('throws WeatherException on non-200 responses', () async {
      final client = MockClient((_) async => http.Response('error', 500));
      final service = WeatherService(client: client);
      expect(
        () => service.searchLocations('Paris'),
        throwsA(isA<WeatherException>()),
      );
    });
  });

  group('WeatherCode', () {
    test('maps known codes to descriptions', () {
      expect(WeatherCode.describe(0), 'Clear sky');
      expect(WeatherCode.describe(95), 'Thunderstorm');
    });

    test('falls back to Unknown for unmapped codes', () {
      expect(WeatherCode.describe(1234), 'Unknown');
    });
  });
}
