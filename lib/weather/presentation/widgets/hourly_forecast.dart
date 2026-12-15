import 'package:material_ui/material_ui.dart';

import '../../domain/entities/hourly_forecast_entity.dart';
import 'forecast_section.dart';
import 'weather_icon.dart';

class HourlyForecast extends StatelessWidget {
  const HourlyForecast(this.items, {super.key});
  final List<HourlyForecastEntity> items;

  @override
  Widget build(BuildContext context) {
    return ForecastSection(
      title: 'Каждые 3 часа',
      icon: Icons.schedule_rounded,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 18),
        child: Row(
          children: [
            for (final item in items) MergeSemantics(child: _Hour(item)),
          ],
        ),
      ),
    );
  }
}

class _Hour extends StatelessWidget {
  const _Hour(this.item);
  final HourlyForecastEntity item;

  @override
  Widget build(BuildContext context) {
    final date = item.date;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: Column(
        children: [
          Text(
            '${weekdays[date.weekday - 1]}, ${date.day}',
            style: const TextStyle(fontSize: 12, color: secondaryText),
          ),
          Text(
            '$hour:$minute',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          WeatherIcon(item.icon, size: 30, description: item.description),
          const SizedBox(height: 6),
          Text(
            '${item.temperature.round()}°',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
