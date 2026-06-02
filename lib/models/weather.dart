/// Current weather conditions for a location.
class CurrentWeather {
  const CurrentWeather({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
    required this.temperatureUnit,
    required this.windSpeedUnit,
  });

  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final DateTime time;
  final String temperatureUnit;
  final String windSpeedUnit;

  factory CurrentWeather.fromJson(
    Map<String, dynamic> current,
    Map<String, dynamic> units,
  ) {
    return CurrentWeather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      apparentTemperature:
          (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      time: DateTime.parse(current['time'] as String),
      temperatureUnit: units['temperature_2m'] as String? ?? '°C',
      windSpeedUnit: units['wind_speed_10m'] as String? ?? 'km/h',
    );
  }
}

/// A single day in the multi-day forecast.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
  });

  final DateTime date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
}

/// Combined current + daily forecast for a location.
class Forecast {
  const Forecast({required this.current, required this.daily});

  final CurrentWeather current;
  final List<DailyForecast> daily;

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final current = CurrentWeather.fromJson(
      json['current'] as Map<String, dynamic>,
      json['current_units'] as Map<String, dynamic>? ?? const {},
    );

    final daily = json['daily'] as Map<String, dynamic>;
    final times = (daily['time'] as List).cast<String>();
    final codes = (daily['weather_code'] as List).cast<num>();
    final maxs = (daily['temperature_2m_max'] as List).cast<num>();
    final mins = (daily['temperature_2m_min'] as List).cast<num>();

    final days = <DailyForecast>[
      for (var i = 0; i < times.length; i++)
        DailyForecast(
          date: DateTime.parse(times[i]),
          weatherCode: codes[i].toInt(),
          tempMax: maxs[i].toDouble(),
          tempMin: mins[i].toDouble(),
        ),
    ];

    return Forecast(current: current, daily: days);
  }
}
