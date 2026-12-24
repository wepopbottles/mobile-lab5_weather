import 'dart:convert';
import 'package:http/http.dart' as http;

import 'city_suggestion.dart';
import 'weather.dart';

class WeatherApiClient {
  Future<Map<String, dynamic>> findCity(String name) async {
    final results = await _searchPlaces(
      name,
      limit: 1,
      errorMessage: (status) => 'Не удалось найти город. Код: $status',
    );
    if (results.isEmpty) {
      throw Exception('Город не найден. Проверьте название.');
    }
    return results.first;
  }

  Future<List<CitySuggestion>> suggestCities(String name) async {
    final results = await _searchPlaces(
      name,
      limit: 5,
      errorMessage: (_) => 'Ошибка поиска городов',
    );
    return results.map(CitySuggestion.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _searchPlaces(
    String name, {
    required int limit,
    required String Function(int) errorMessage,
  }) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': limit.toString(),
      'language': 'ru',
      'format': 'json',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception(errorMessage(response.statusCode));
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List? ?? [];
    return results.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getForecast(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,pressure_msl',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_days': '3',
      'timezone': 'auto',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Ошибка погодного сервера. Код: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Weather> getWeather(String cityName) async {
    final place = await findCity(cityName);

    final lat = (place['latitude'] as num).toDouble();
    final lon = (place['longitude'] as num).toDouble();

    final data = await getForecast(lat, lon);

    return Weather.fromJson(
      data,
      place['name'] as String,
      (place['country'] ?? '').toString(),
    );
  }
}
