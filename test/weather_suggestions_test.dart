import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/city_suggestion.dart';
import 'package:weather_app/weather_api_client.dart';
import 'package:weather_app/weather_state.dart';

class PendingSuggestionClient extends WeatherApiClient {
  final requests = <String, Completer<List<CitySuggestion>>>{};

  @override
  Future<List<CitySuggestion>> suggestCities(String name) {
    final response = Completer<List<CitySuggestion>>();
    requests[name] = response;
    return response.future;
  }
}

void main() {
  late PendingSuggestionClient client;
  late WeatherState state;

  setUp(() {
    client = PendingSuggestionClient();
    state = WeatherState(client);
  });
  tearDown(() => state.dispose());

  test(
    'an older response cannot replace suggestions for newer input',
    () async {
      final oldRequest = state.getSuggestions('Мо');
      final newRequest = state.getSuggestions('Ка');

      client.requests['Ка']!.complete([const CitySuggestion(name: 'Казань')]);
      await newRequest;
      client.requests['Мо']!.complete([const CitySuggestion(name: 'Москва')]);
      await oldRequest;

      expect(state.suggestions.map((city) => city.name), ['Казань']);
    },
  );

  test(
    'clearing the input keeps suggestions empty after a late response',
    () async {
      final pending = state.getSuggestions('Мо');

      await state.getSuggestions('');
      expect(state.suggestions, isEmpty);
      client.requests['Мо']!.complete([const CitySuggestion(name: 'Москва')]);
      await pending;

      expect(client.requests.keys, ['Мо']);
      expect(state.suggestions, isEmpty);
    },
  );

  test('a late error cannot clear suggestions for newer input', () async {
    final oldRequest = state.getSuggestions('Мо');
    final newRequest = state.getSuggestions('Ка');

    client.requests['Ка']!.complete([const CitySuggestion(name: 'Казань')]);
    await newRequest;
    client.requests['Мо']!.completeError(StateError('old request failed'));
    await oldRequest;

    expect(state.suggestions.map((city) => city.name), ['Казань']);
  });
}
