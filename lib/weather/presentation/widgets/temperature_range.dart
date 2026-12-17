import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/daily_forecast_entity.dart';

class TemperatureRange extends StatelessWidget {
  const TemperatureRange(this.day, this.low, this.high, {super.key});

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
                ? 0.0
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
