import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.weatherapi.com/v1/forecast.json';

  /// Fetches weather for any city or "auto:ip" (current location)
  Future<WeatherModel> getWeather(String query) async {
    final apiKey = dotenv.env['WEATHER_API_KEY'];

    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API key is missing. Please add WEATHER_API_KEY to your .env file.');
    }

    final url = Uri.parse(
      '$_baseUrl?key=$apiKey&q=$query&days=7&aqi=no&alerts=no',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return WeatherModel.fromJson(jsonData);
      } else if (response.statusCode == 400) {
        throw Exception('City not found. Please check the spelling.');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your .env file.');
      } else {
        throw Exception('Failed to fetch weather data. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Timeout')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow; // Let other errors bubble up
    }
  }

  /// Convenience method for current location
  Future<WeatherModel> getWeatherByLocation() async {
    return await getWeather('auto:ip');
  }
}