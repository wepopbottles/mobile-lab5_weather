import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';

void main() {
  testWidgets(
    'search shows city details and selecting a suggestion loads weather',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final citySearches = <String>[];
      final client = MockClient((request) async {
        final params = request.url.queryParameters;

        if (request.url.path == '/v1/search' && params['count'] == '5') {
          expectSync(params['name'], 'Ка');
          return http.Response(
            jsonEncode({
              'results': [
                {'name': 'Казань', 'admin1': 'Татарстан', 'country': 'Россия'},
                {'name': 'Калуга', 'country': 'Россия'},
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path == '/v1/search' && params['count'] == '1') {
          final name = params['name']!;
          citySearches.add(name);
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'name': name,
                  'country': 'Россия',
                  'latitude': 55,
                  'longitude': 49,
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        expectSync(request.url.path, '/v1/forecast');
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 12,
              'relative_humidity_2m': 60,
              'wind_speed_10m': 5,
              'pressure_msl': 1012,
              'weather_code': 0,
            },
            'daily': {
              'time': ['2026-12-18'],
              'weather_code': [0],
              'temperature_2m_max': [13],
              'temperature_2m_min': [8],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(const WeatherApp());
        await tester.pumpAndSettle();

        final field = find.byType(TextField);
        await tester.enterText(field, 'Ка');
        await tester.pumpAndSettle();

        await tester.pump();

        final kazan = find.widgetWithText(ListTile, 'Казань');
        expect(kazan, findsOneWidget);
        expect(
          find.descendant(of: kazan, matching: find.text('Татарстан, Россия')),
          findsOneWidget,
        );
        final kaluga = find.widgetWithText(ListTile, 'Калуга');
        expect(
          find.descendant(of: kaluga, matching: find.text(', Россия')),
          findsOneWidget,
        );

        await tester.tap(kazan);
        await tester.pumpAndSettle();

        expect(citySearches, ['Москва', 'Казань']);
        expect(tester.widget<TextField>(field).controller!.text, 'Казань');
        expect(find.byType(ListTile), findsNothing);
        expect(find.text('Казань, Россия'), findsOneWidget);
      }, () => client);
    },
  );
}
