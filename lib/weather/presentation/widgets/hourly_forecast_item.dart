import 'package:material_ui/material_ui.dart';

import '../../domain/entities/hourly_forecast_entity.dart';
import 'forecast_section.dart';
import 'weather_icon.dart';

class HourlyForecastItem extends StatelessWidget {
  const HourlyForecastItem(this.item, {super.key});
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
