import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../models/weather_code.dart';

/// Large hero card showing the current temperature and conditions.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({super.key, required this.current});

  final CurrentWeather current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B82F6), Color(0xFF1E3A8A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                WeatherCode.icon(current.weatherCode),
                color: scheme.onPrimary,
                size: 56,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${current.temperature.round()}${current.temperatureUnit}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      WeatherCode.describe(current.weatherCode),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: scheme.onPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Metric(
                icon: Icons.thermostat_rounded,
                label: 'Feels like',
                value:
                    '${current.apparentTemperature.round()}${current.temperatureUnit}',
              ),
              _Metric(
                icon: Icons.water_drop_rounded,
                label: 'Humidity',
                value: '${current.humidity}%',
              ),
              _Metric(
                icon: Icons.air_rounded,
                label: 'Wind',
                value: '${current.windSpeed.round()} ${current.windSpeedUnit}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;
    return Column(
      children: [
        Icon(icon, color: onPrimary, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleSmall
              ?.copyWith(color: onPrimary, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: onPrimary.withValues(alpha: 0.85)),
        ),
      ],
    );
  }
}
