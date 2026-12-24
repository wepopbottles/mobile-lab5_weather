import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'city_suggestion.dart';
import 'weather.dart';
import 'weather_api_client.dart';

class WeatherState extends ChangeNotifier {
  final WeatherApiClient client;

  Weather? weather;
  bool isLoading = false;
  String? error;
  String get cityName => weather?.city ?? 'Москва';
  List<String> favorites = [];
  List<CitySuggestion> suggestions = [];
  int _suggestionRequestId = 0;

  WeatherState(this.client);

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    favorites = prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> search(String city) async {
    final trimmed = city.trim();

    if (trimmed.isEmpty) {
      error = 'Введите название города.';
      notifyListeners();
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      weather = await client.getWeather(trimmed);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> getSuggestions(String city) async {
    final name = city.trim();
    if (name.length < 2) {
      clearSuggestions();
      return;
    }

    final requestId = ++_suggestionRequestId;
    List<CitySuggestion> result;
    try {
      result = await client.suggestCities(name);
    } catch (_) {
      result = [];
    }

    if (requestId != _suggestionRequestId) return;
    suggestions = result;
    notifyListeners();
  }

  void clearSuggestions() {
    _suggestionRequestId++;
    suggestions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _suggestionRequestId++;
    super.dispose();
  }

  Future<void> toggleFavorite() async {
    if (weather == null) return;

    final name = weather!.city;

    if (!favorites.remove(name)) {
      favorites.add(name);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites);

    notifyListeners();
  }

  bool get isFavorite => favorites.contains(weather?.city);
}
