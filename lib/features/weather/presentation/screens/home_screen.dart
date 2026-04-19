import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/weather_model.dart';
import '../providers/weather_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherNotifierProvider);
    final isCelsius = ref.watch(
      weatherNotifierProvider.notifier.select((notifier) => notifier.isCelsius),
    );

    return Scaffold(
      body: weatherAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (error, stack) => Scaffold(
          appBar: AppBar(
            title: const Text('Clima'),
            backgroundColor: const Color.fromARGB(0, 236, 225, 225),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => ref.invalidate(weatherNotifierProvider),
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 178, 197, 221),
                  Color.fromARGB(255, 196, 217, 245)
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 90, color: Colors.redAccent),
                    const SizedBox(height: 24),
                    const Text('City not found',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, color: Colors.white70)),
                    const SizedBox(height: 40),
                    ElevatedButton.icon(
                      onPressed: () =>
                          ref.read(weatherNotifierProvider.notifier).refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 52)),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => _showCitySearchDialog(context, ref),
                      icon: const Icon(Icons.search),
                      label: const Text('Search Another City'),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(200, 52),
                          side: const BorderSide(color: Colors.white70)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        data: (weather) => RefreshIndicator(
          onRefresh: () => ref.read(weatherNotifierProvider.notifier).refresh(),
          color: Colors.white,
          child: Container(
            decoration: BoxDecoration(gradient: _getWeatherGradient(weather)),
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildAppBarContent(context, ref, weather, isCelsius),
                      const SizedBox(height: 20),
                      _buildAnimatedIcon(weather), // ← Safe fallback icon
                      const SizedBox(height: 20),
                      Text('${weather.city}, ${weather.country}',
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                          '${isCelsius ? weather.tempC.round() : weather.tempF.round()}°',
                          style: const TextStyle(
                              fontSize: 92,
                              fontWeight: FontWeight.w200,
                              height: 0.9)),
                      Text(weather.condition,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w400)),
                      const SizedBox(height: 8),
                      Text(
                          'Feels like ${isCelsius ? weather.feelsLikeC.round() : weather.feelsLikeF.round()}°',
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white70)),
                      const SizedBox(height: 40),
                      _buildQuickStats(weather, isCelsius),
                      const SizedBox(height: 50),
                      const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('7-DAY FORECAST',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5))),
                      const SizedBox(height: 16),
                      _buildForecastList(weather),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== HELPER METHODS (copy from here down) ====================
  Widget _buildAppBarContent(BuildContext context, WidgetRef ref,
      WeatherModel weather, bool isCelsius) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30)),
          child: Row(
            children: [
              GestureDetector(
                  onTap: () => ref
                      .read(weatherNotifierProvider.notifier)
                      .toggleTemperatureUnit(),
                  child: Text('°C',
                      style: TextStyle(
                          fontWeight:
                              isCelsius ? FontWeight.bold : FontWeight.normal,
                          color: isCelsius ? Colors.white : Colors.white70))),
              const Text('  /  '),
              GestureDetector(
                  onTap: () => ref
                      .read(weatherNotifierProvider.notifier)
                      .toggleTemperatureUnit(),
                  child: Text('°F',
                      style: TextStyle(
                          fontWeight:
                              !isCelsius ? FontWeight.bold : FontWeight.normal,
                          color: !isCelsius ? Colors.white : Colors.white70))),
            ],
          ),
        ),
        IconButton(
            icon: const Icon(Icons.search, size: 28),
            onPressed: () => _showCitySearchDialog(context, ref)),
      ],
    );
  }

  void _showCitySearchDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Search City',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(221, 236, 232, 232),
              fontSize: 20),
        ),
        content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g. Lagos, New York, London',
            ),
            
            autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final city = controller.text.trim();
              if (city.isNotEmpty) {
                ref
                    .read(weatherNotifierProvider.notifier)
                    .fetchWeather(customCity: city);
              }
              Navigator.pop(context);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedIcon(WeatherModel weather) {
    return Icon(_getWeatherIcon(weather),
        size: 240, color: Colors.white); // ← Safe fallback (no Lottie yet)
  }

  IconData _getWeatherIcon(WeatherModel weather) {
    final code = weather.conditionCode;
    if (code == 1000) return Icons.wb_sunny;
    if ([1003, 1006, 1009].contains(code)) return Icons.cloud;
    if (code >= 1063 && code <= 1201) return Icons.water_drop;
    if (code >= 1273) return Icons.thunderstorm;
    if (code >= 1210) return Icons.ac_unit;
    return Icons.cloud;
  }

  LinearGradient _getWeatherGradient(WeatherModel weather) {
    if (!weather.isDay)
      return const LinearGradient(
          colors: [Color(0xFF1E2937), Color(0xFF334155)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter);
    final cond = weather.condition.toLowerCase();
    if (cond.contains('sun') || cond.contains('clear'))
      return const LinearGradient(
          colors: [Color(0xFFf59e0b), Color(0xFFec4899)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter);
    if (cond.contains('rain') || cond.contains('drizzle'))
      return const LinearGradient(
          colors: [Color(0xFF64748b), Color(0xFF1e2937)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter);
    if (cond.contains('cloud'))
      return const LinearGradient(
          colors: [Color(0xFF64748b), Color(0xFF94a3b8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter);
    return const LinearGradient(
        colors: [Color(0xFF0ea5e9), Color(0xFF22d3ee)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter);
  }

  Widget _buildQuickStats(WeatherModel weather, bool isCelsius) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _statCard('Feels like',
            '${isCelsius ? weather.feelsLikeC.round() : weather.feelsLikeF.round()}°'),
        _statCard('Humidity', '${weather.humidity}%'),
        _statCard('Wind', '${weather.windKph.round()} km/h'),
      ],
    );
  }

  Widget _statCard(String label, String value) => Column(children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))
      ]);

  Widget _buildForecastList(WeatherModel weather) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: weather.dailyForecast.length,
        itemBuilder: (context, index) {
          final day = weather.dailyForecast[index];
          return Container(
            width: 110,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(day.dayName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Icon(_getWeatherIconForForecast(day.conditionCode),
                    size: 48, color: Colors.white),
                const SizedBox(height: 8),
                Text('${day.maxTempC.round()}° / ${day.minTempC.round()}°',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getWeatherIconForForecast(int code) {
    if (code == 1000) return Icons.wb_sunny;
    if ([1003, 1006, 1009].contains(code)) return Icons.cloud;
    if (code >= 1063 && code <= 1201) return Icons.water_drop;
    if (code >= 1273) return Icons.thunderstorm;
    if (code >= 1210) return Icons.ac_unit;
    return Icons.cloud;
  }
}
