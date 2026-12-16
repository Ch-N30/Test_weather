import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/daily_forecast_entity.dart';
import 'forecast_section.dart';
import 'weather_icon.dart';

class DailyForecast extends StatelessWidget {
  const DailyForecast(this.days, {super.key, this.onDayTap});
  final List<DailyForecastEntity> days;
  final void Function(DailyForecastEntity)? onDayTap;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final low = days.map((d) => d.minTemperature).reduce(min);
    final high = days.map((d) => d.maxTemperature).reduce(max);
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
    return ForecastSection(
      title: days.length == 5 ? 'На 5 дней' : 'По дням',
      icon: Icons.calendar_month_outlined,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Column(
          children: [
            for (final day in days)
              InkWell(
                onTap: onDayTap == null ? null : () => onDayTap!(day),
                child: Semantics(
                  container: true,
                  button: onDayTap != null,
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
                          child: _TemperatureRange(day, low, high),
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
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TemperatureRange extends StatelessWidget {
  const _TemperatureRange(this.day, this.low, this.high);

  final DailyForecastEntity day;
  final double low;
  final double high;

  @override
  Widget build(BuildContext context) {
    final range = high - low;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          color: const Color(0xFFEAF0F6),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = range == 0
                ? 0
                : max(0.0, constraints.maxWidth - 6) / range;
            return Padding(
              padding: EdgeInsets.only(
                left: (day.minTemperature - low) * scale,
                right: (high - day.maxTemperature) * scale,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF61BAF2), Color(0xFFFFBD50)],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
