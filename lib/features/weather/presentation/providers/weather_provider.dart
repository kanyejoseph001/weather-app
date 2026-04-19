import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/weather_service.dart';
import '../../data/services/location_service.dart';
import '../../data/models/weather_model.dart';

final weatherServiceProvider = Provider<WeatherService>((ref) => WeatherService());
final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

final weatherNotifierProvider =
    NotifierProvider<WeatherNotifier, AsyncValue<WeatherModel>>(() => WeatherNotifier());

class WeatherNotifier extends Notifier<AsyncValue<WeatherModel>> {
  String _query = 'auto:ip';
  bool _isCelsius = true;
  WeatherModel? _cachedWeather;

  static const String _cacheKey = 'last_weather';

  @override
  AsyncValue<WeatherModel> build() {
    _loadCachedWeather();
    return const AsyncValue.loading();
  }

  Future<void> _loadCachedWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedString = prefs.getString(_cacheKey);
      if (cachedString != null) {
        final json = jsonDecode(cachedString);
        _cachedWeather = WeatherModel.fromJson(json);
        state = AsyncValue.data(_cachedWeather!);
      }
    } catch (_) {}
    // After showing cache, try to fetch fresh data
    fetchWeather();
  }

  Future<void> _saveToCache(WeatherModel weather) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(weather.toJson());
      await prefs.setString(_cacheKey, jsonString);
      _cachedWeather = weather;
    } catch (_) {}
  }

  Future<void> fetchWeather({String? customCity}) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(weatherServiceProvider);
      final query = customCity ?? _query;
      _query = query;

      final weather = await service.getWeather(query);
      state = AsyncValue.data(weather);
      await _saveToCache(weather); // ← save offline
    } catch (e, stackTrace) {
      // If we have cache, show it with a small error
      if (_cachedWeather != null) {
        state = AsyncValue.data(_cachedWeather!);
        // You can show a small snackbar "Using cached data" if you want
      } else {
        state = AsyncValue.error(e, stackTrace);
      }
    }
  }

  void toggleTemperatureUnit() {
    _isCelsius = !_isCelsius;
    state = state.whenData((data) => data);
  }

  bool get isCelsius => _isCelsius;

  Future<void> refresh() async {
    await fetchWeather(customCity: _query);
  }
}