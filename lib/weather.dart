import 'package:flutter/material.dart';

class Weather {
  final String city;
  final String country;
  final double temperature;
  final int humidity;
  final double windSpeed;
  final double pressure;
  final int weatherCode;
  final List<ForecastDay> forecast;

  Weather({
    required this.city,
    required this.country,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
    required this.forecast,
  });

  factory Weather.fromJson(
    Map<String, dynamic> json,
    String city,
    String country,
  ) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final dates = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final highs = daily['temperature_2m_max'] as List;
    final lows = daily['temperature_2m_min'] as List;

    final forecast = <ForecastDay>[];
    for (var i = 0; i < dates.length; i++) {
      forecast.add(
        ForecastDay(
          date: dates[i].toString(),
          code: (codes[i] as num).toInt(),
          high: (highs[i] as num).toDouble(),
          low: (lows[i] as num).toDouble(),
        ),
      );
    }

    return Weather(
      city: city,
      country: country,
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      pressure: (current['pressure_msl'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      forecast: forecast,
    );
  }
}

class ForecastDay {
  final String date;
  final int code;
  final double high;
  final double low;

  ForecastDay({
    required this.date,
    required this.code,
    required this.high,
    required this.low,
  });
}

(String, IconData) weatherCondition(int code) {
  return switch (code) {
    0 => ('Ясно', Icons.wb_sunny_rounded),
    1 || 2 => ('Переменная облачность', Icons.cloud_rounded),
    3 => ('Облачно', Icons.cloud_rounded),
    >= 45 && <= 48 => ('Туман', Icons.foggy),
    >= 51 && <= 67 => ('Дождь', Icons.water_drop_rounded),
    >= 71 && <= 77 => ('Снег', Icons.ac_unit_rounded),
    >= 80 && <= 82 => ('Ливень', Icons.water_drop_rounded),
    >= 85 && <= 86 => ('Снегопад', Icons.ac_unit_rounded),
    >= 95 => ('Гроза', Icons.flash_on_rounded),
    _ => ('Неизвестно', Icons.cloud),
  };
}
