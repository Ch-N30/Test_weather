import 'package:material_ui/material_ui.dart';

import '../domain/entities/daily_forecast_entity.dart';
import '../domain/entities/hourly_forecast_entity.dart';
import 'widgets/hourly_forecast.dart';
import 'widgets/weather_icon.dart';

class DayDetailsScreen extends StatelessWidget {
  const DayDetailsScreen({
    super.key,
    required this.city,
    required this.day,
    required this.hourly,
  });

  final String city;
  final DailyForecastEntity day;
  final List<HourlyForecastEntity> hourly;

  @override
  Widget build(BuildContext context) {
    final date = day.date;
    final dayNumber = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: const Color(0xFFEDF4FB),
      appBar: AppBar(
        title: const Text('Прогноз на день'),
        leading: IconButton(
          tooltip: 'Назад',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              city,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text('$dayNumber.$month.${date.year}'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    WeatherIcon(day.icon, size: 96),
                    if (day.description != null)
                      Text(day.description!),
                    const SizedBox(height: 12),
                    Text('Минимум: ${day.minTemperature.round()}°'),
                    Text('Максимум: ${day.maxTemperature.round()}°'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (hourly.isEmpty)
              const Center(child: Text('Прогноз по времени недоступен'))
            else
              HourlyForecast(hourly),
          ],
        ),
      ),
    );
  }
}
