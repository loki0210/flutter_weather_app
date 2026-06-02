import 'package:flutter/material.dart';

import '../models/location.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.service});

  /// Optional injected service, primarily for tests.
  final WeatherService? service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WeatherService _service = widget.service ?? WeatherService();
  final TextEditingController _searchController = TextEditingController();

  List<Location> _suggestions = const [];
  Location? _selected;
  Forecast? _forecast;

  bool _searching = false;
  bool _loadingForecast = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Show something useful on first launch.
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final results = await _service.searchLocations('London');
      if (!mounted) return;
      if (results.isNotEmpty) {
        await _selectLocation(results.first);
      }
    } catch (_) {
      // Ignore bootstrap failures; the user can search manually.
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _suggestions = const []);
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await _service.searchLocations(query);
      if (!mounted) return;
      setState(() => _suggestions = results);
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _selectLocation(Location location) async {
    setState(() {
      _selected = location;
      _suggestions = const [];
      _loadingForecast = true;
      _error = null;
      _searchController.text = location.name;
    });
    FocusScope.of(context).unfocus();
    try {
      final forecast = await _service.fetchForecast(location);
      if (!mounted) return;
      setState(() => _forecast = forecast);
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loadingForecast = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      Icon(Icons.wb_sunny_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Flutter Weather',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SearchField(
                    controller: _searchController,
                    searching: _searching,
                    onChanged: _runSearch,
                    onClear: () {
                      _searchController.clear();
                      setState(() => _suggestions = const []);
                    },
                  ),
                ),
                Expanded(
                  child: _buildBody(theme),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_suggestions.isNotEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final loc = _suggestions[index];
          return ListTile(
            key: ValueKey('suggestion-${loc.latitude}-${loc.longitude}'),
            leading: const Icon(Icons.place_outlined),
            title: Text(loc.name),
            subtitle: Text(loc.displayName),
            onTap: () => _selectLocation(loc),
          );
        },
      );
    }

    if (_error != null) {
      return _CenteredMessage(
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        message: _error!,
        action: _selected == null
            ? null
            : FilledButton.tonal(
                onPressed: () => _selectLocation(_selected!),
                child: const Text('Retry'),
              ),
      );
    }

    if (_loadingForecast && _forecast == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final forecast = _forecast;
    if (forecast == null || _selected == null) {
      return const _CenteredMessage(
        icon: Icons.search_rounded,
        title: 'Search for a city',
        message: 'Type a city name above to see the weather.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _selectLocation(_selected!),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            _selected!.displayName,
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          CurrentWeatherCard(current: forecast.current),
          const SizedBox(height: 24),
          Text(
            '7-day forecast',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          DailyForecastList(days: forecast.daily, unit: forecast.current.temperatureUnit),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.searching,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool searching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onChanged,
      decoration: InputDecoration(
        hintText: 'Search city…',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: searching
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : (controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: onClear,
                  )),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
