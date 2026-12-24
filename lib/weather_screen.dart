import 'package:flutter/material.dart';
import 'weather.dart';
import 'weather_api_client.dart';
import 'weather_state.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late WeatherState state;
  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();

    state = WeatherState(WeatherApiClient());
    state.loadFavorites();
    state.search('Москва');
  }

  @override
  void dispose() {
    controller.dispose();
    state.dispose();
    super.dispose();
  }

  void search() {
    state.search(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF2F6FC),
          appBar: AppBar(
            title: const Text('Прогноз погоды'),
            backgroundColor: const Color(0xFFF2F6FC),
          ),
          body: SafeArea(
            child: ListView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                searchBox(),
                const SizedBox(height: 16),
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.error != null)
                  errorCard()
                else if (state.weather != null)
                  weatherContent(state.weather!),
                const SizedBox(height: 18),
                favoritesBox(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget searchBox() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => search(),
                onChanged: (value) {
                  state.getSuggestions(value);
                },
                decoration: InputDecoration(
                  hintText: 'Введите город',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: search,
              icon: const Icon(Icons.search),
              style: IconButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: const Color(0xFF3978D4),
              ),
            ),
          ],
        ),
        if (state.suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  for (final city in state.suggestions)
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(city.name),
                      subtitle: Text('${city.region}, ${city.country}'),
                      onTap: () {
                        controller.text = city.name;
                        state.clearSuggestions();
                        state.search(city.name);
                      },
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget weatherContent(Weather weather) {
    final (description, icon) = weatherCondition(weather.weatherCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          color: const Color(0xFF3978D4),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      '${weather.city}, ${weather.country}',
                      style: const TextStyle(color: Colors.white, fontSize: 22),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: state.toggleFavorite,
                    icon: Icon(
                      state.isFavorite ? Icons.star : Icons.star_border,
                    ),
                    color: Colors.white,
                  ),
                ],
              ),
              Icon(icon, size: 90, color: Colors.white),
              Text(
                '${weather.temperature.round()}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                description,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  indicator(
                    Icons.water_drop,
                    'Влажность',
                    '${weather.humidity}%',
                  ),
                  indicator(
                    Icons.air,
                    'Ветер',
                    '${weather.windSpeed.round()} км/ч',
                  ),
                  indicator(
                    Icons.speed,
                    'Давление',
                    '${weather.pressure.round()} hPa',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Прогноз на 3 дня',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final day in weather.forecast) forecastRow(day),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget indicator(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }

  Widget forecastRow(ForecastDay day) {
    final (description, icon) = weatherCondition(day.code);
    final date = DateTime.parse(day.date);

    final weekday = [
      'Пн',
      'Вт',
      'Ср',
      'Чт',
      'Пт',
      'Сб',
      'Вс',
    ][date.weekday - 1];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 50, child: Text(weekday)),
          Icon(icon, size: 28, color: const Color(0xFF3978D4)),
          const SizedBox(width: 12),
          Expanded(child: Text(description)),
          Text(
            '${day.low.round()}° / ${day.high.round()}°',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget errorCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 8),
            Text(state.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => state.search(
                controller.text.isEmpty ? state.cityName : controller.text,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget favoritesBox() {
    if (state.favorites.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Избранные города',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            for (final city in state.favorites)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.star, color: Colors.amber),
                title: Text(city),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  controller.text = city;
                  state.search(city);
                },
              ),
          ],
        ),
      ),
    );
  }
}
