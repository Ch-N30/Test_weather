import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/daily_forecast_entity.dart';
import 'forecast_section.dart';
import 'daily_forecast_row.dart';

class DailyForecast extends StatelessWidget {
  const DailyForecast(this.days, {super.key});
  final List<DailyForecastEntity> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final low = days.map((d) => d.minTemperature).reduce(min);
    final high = days.map((d) => d.maxTemperature).reduce(max);
    return ForecastSection(
      title: days.length == 5 ? 'На 5 дней' : 'По дням',
      icon: Icons.calendar_month_outlined,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Column(
          children: [
            for (final day in days)
              DailyForecastRow(day, low, high),
          ],
        ),
      ),
    );
  }
}
