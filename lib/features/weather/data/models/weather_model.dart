import 'package:intl/intl.dart';

class WeatherModel {
  final String city;
  final String country;
  final double tempC;
  final double tempF;
  final String condition;
  final int conditionCode;
  final int humidity;
  final double windKph;
  final double feelsLikeC;
  final double feelsLikeF;
  final bool isDay;
  final List<DailyForecast> dailyForecast;

  WeatherModel({
    required this.city,
    required this.country,
    required this.tempC,
    required this.tempF,
    required this.condition,
    required this.conditionCode,
    required this.humidity,
    required this.windKph,
    required this.feelsLikeC,
    required this.feelsLikeF,
    required this.isDay,
    required this.dailyForecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] ?? json; // support both API + cached format
    final forecastList = (json['forecast']?['forecastday'] ?? json['dailyForecast']) as List;

    return WeatherModel(
      city: json['location']?['name'] ?? json['city'],
      country: json['location']?['country'] ?? json['country'],
      tempC: current['temp_c']?.toDouble() ?? current['tempC'],
      tempF: current['temp_f']?.toDouble() ?? current['tempF'],
      condition: current['condition']?['text'] ?? current['condition'],
      conditionCode: current['condition']?['code'] ?? current['conditionCode'],
      humidity: current['humidity'],
      windKph: current['wind_kph']?.toDouble() ?? current['windKph'],
      feelsLikeC: current['feelslike_c']?.toDouble() ?? current['feelsLikeC'],
      feelsLikeF: current['feelslike_f']?.toDouble() ?? current['feelsLikeF'],
      isDay: current['is_day'] == 1 || current['isDay'] == true,
      dailyForecast: forecastList
          .map((day) => DailyForecast.fromJson(day))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'country': country,
      'tempC': tempC,
      'tempF': tempF,
      'condition': condition,
      'conditionCode': conditionCode,
      'humidity': humidity,
      'windKph': windKph,
      'feelsLikeC': feelsLikeC,
      'feelsLikeF': feelsLikeF,
      'isDay': isDay,
      'dailyForecast': dailyForecast.map((d) => d.toJson()).toList(),
    };
  }
}

class DailyForecast {
  final String date;
  final String dayName;
  final double maxTempC;
  final double maxTempF;
  final double minTempC;
  final double minTempF;
  final String condition;
  final int conditionCode;

  DailyForecast({
    required this.date,
    required this.dayName,
    required this.maxTempC,
    required this.maxTempF,
    required this.minTempC,
    required this.minTempF,
    required this.condition,
    required this.conditionCode,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    final dayData = json['day'] ?? json;
    return DailyForecast(
      date: json['date'] ?? '',
      dayName: json['dayName'] ?? DateFormat('EEE').format(DateTime.parse(json['date'] ?? DateTime.now().toString())),
      maxTempC: dayData['maxtemp_c']?.toDouble() ?? dayData['maxTempC'],
      maxTempF: dayData['maxtemp_f']?.toDouble() ?? dayData['maxTempF'],
      minTempC: dayData['mintemp_c']?.toDouble() ?? dayData['minTempC'],
      minTempF: dayData['mintemp_f']?.toDouble() ?? dayData['minTempF'],
      condition: dayData['condition']?['text'] ?? dayData['condition'],
      conditionCode: dayData['condition']?['code'] ?? dayData['conditionCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'dayName': dayName,
      'maxTempC': maxTempC,
      'maxTempF': maxTempF,
      'minTempC': minTempC,
      'minTempF': minTempF,
      'condition': condition,
      'conditionCode': conditionCode,
    };
  }
}