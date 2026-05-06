import 'package:dio/dio.dart';

class WeatherService {
  WeatherService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<WeatherInfo?> getCurrentWeather({
    double latitude = 10.8231,
    double longitude = 106.6297,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m',
        'temperature_unit': 'celsius',
        'timezone': 'auto',
        'forecast_days': 1,
      },
    );

    final current = response.data?['current'];
    if (current is! Map<String, dynamic>) return null;

    final temperature = current['temperature_2m'];
    if (temperature is! num) return null;

    return WeatherInfo(temperatureCelsius: temperature.toDouble());
  }
}

class WeatherInfo {
  const WeatherInfo({required this.temperatureCelsius});

  final double temperatureCelsius;
}
