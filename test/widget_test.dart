import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_weather_app/screens/home_screen.dart';
import 'package:flutter_weather_app/services/weather_service.dart';

WeatherService _fakeService() {
  final client = MockClient((request) async {
    if (request.url.host.contains('geocoding')) {
      return http.Response(
        jsonEncode({
          'results': [
            {
              'name': 'London',
              'latitude': 51.5,
              'longitude': -0.12,
              'country': 'United Kingdom',
            }
          ]
        }),
        200,
      );
    }
    return http.Response(
      jsonEncode({
        'current_units': {'temperature_2m': '°C', 'wind_speed_10m': 'km/h'},
        'current': {
          'time': '2026-06-02T01:00',
          'temperature_2m': 15.0,
          'relative_humidity_2m': 80,
          'apparent_temperature': 14.0,
          'weather_code': 3,
          'wind_speed_10m': 9.0,
        },
        'daily': {
          'time': ['2026-06-02', '2026-06-03'],
          'weather_code': [3, 0],
          'temperature_2m_max': [18.0, 20.0],
          'temperature_2m_min': [10.0, 11.0],
        },
      }),
      200,
    );
  });
  return WeatherService(client: client);
}

void main() {
  testWidgets('renders current weather after bootstrap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(service: _fakeService())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Flutter Weather'), findsOneWidget);
    expect(find.text('15°C'), findsOneWidget);
    expect(find.text('7-day forecast'), findsOneWidget);
    expect(find.text('Overcast'), findsWidgets);
  });

  testWidgets('shows suggestions when searching', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(service: _fakeService())),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Lon');
    await tester.pumpAndSettle();

    expect(find.text('London, United Kingdom'), findsOneWidget);
  });
}
