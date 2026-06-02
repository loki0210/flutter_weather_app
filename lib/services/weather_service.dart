import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/location.dart';
import '../models/weather.dart';

/// Thrown when a weather/geocoding request fails.
class WeatherException implements Exception {
  WeatherException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thin client for the free, key-less Open-Meteo APIs.
///
/// - Geocoding: https://geocoding-api.open-meteo.com
/// - Forecast:  https://api.open-meteo.com
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _geocodingBase = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _forecastBase = 'https://api.open-meteo.com/v1/forecast';

  /// Searches for places matching [query] (city name).
  Future<List<Location>> searchLocations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final uri = Uri.parse(_geocodingBase).replace(queryParameters: {
      'name': trimmed,
      'count': '5',
      'language': 'en',
      'format': 'json',
    });

    final response = await _get(uri);
    final body = jsonDecode(response) as Map<String, dynamic>;
    final results = body['results'] as List?;
    if (results == null) return const [];

    return results
        .cast<Map<String, dynamic>>()
        .map(Location.fromJson)
        .toList(growable: false);
  }

  /// Fetches the current conditions and a 7-day forecast for [location].
  Future<Forecast> fetchForecast(Location location) async {
    final uri = Uri.parse(_forecastBase).replace(queryParameters: {
      'latitude': location.latitude.toString(),
      'longitude': location.longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '7',
    });

    final response = await _get(uri);
    final body = jsonDecode(response) as Map<String, dynamic>;
    return Forecast.fromJson(body);
  }

  Future<String> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri);
    } catch (_) {
      throw WeatherException('Network error. Check your connection.');
    }
    if (response.statusCode != 200) {
      throw WeatherException(
        'Request failed (${response.statusCode}). Please try again.',
      );
    }
    return response.body;
  }

  void dispose() => _client.close();
}
