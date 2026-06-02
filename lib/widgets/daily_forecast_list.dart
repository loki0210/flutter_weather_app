import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../models/weather_code.dart';

/// Vertical list of upcoming days with high/low temperatures.
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({
    super.key,
    required this.days,
    required this.unit,
  });

  final List<DailyForecast> days;
  final String unit;

  static const _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  String _label(DateTime date, int index) {
    if (index == 0) return 'Today';
    return _weekdays[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _DailyRow(
              label: _label(days[i].date, i),
              day: days[i],
              unit: unit,
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.label,
    required this.day,
    required this.unit,
  });

  final String label;
  final DailyForecast day;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Icon(WeatherCode.icon(day.weatherCode),
              color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              WeatherCode.describe(day.weatherCode),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${day.tempMax.round()}$unit',
            style:
                theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Text(
            '${day.tempMin.round()}$unit',
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
