import 'package:material_ui/material_ui.dart';

import '../../domain/entities/daily_forecast_entity.dart';
import 'forecast_section.dart';
import 'temperature_range.dart';
import 'weather_icon.dart';

class DailyForecastRow extends StatelessWidget {
  const DailyForecastRow(this.day, this.low, this.high, {super.key});

  final DailyForecastEntity day;
  final double low;
  final double high;

  @override
  Widget build(BuildContext context) {
    const months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'мая',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек',
    ];
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text.rich(
                TextSpan(
                  text: '${weekdays[day.date.weekday - 1]}  ',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${day.date.day} ${months[day.date.month - 1]}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: secondaryText,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WeatherIcon(
              day.icon,
              size: 28,
              description: day.description,
            ),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(38),
              child: Text(
                '${day.minTemperature.round()}°',
                textAlign: TextAlign.end,
                semanticsLabel:
                    'Минимум ${day.minTemperature.round()}°',
                style: const TextStyle(
                  fontSize: 16,
                  color: secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: TemperatureRange(day, low, high),
            ),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(38),
              child: Text(
                '${day.maxTemperature.round()}°',
                textAlign: TextAlign.start,
                semanticsLabel:
                    'Максимум ${day.maxTemperature.round()}°',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
