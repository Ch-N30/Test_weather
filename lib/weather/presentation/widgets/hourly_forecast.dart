import 'package:material_ui/material_ui.dart';

import '../../domain/entities/hourly_forecast_entity.dart';
import 'forecast_section.dart';
import 'hourly_forecast_item.dart';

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
            for (final item in items) MergeSemantics(child: HourlyForecastItem(item)),
          ],
        ),
      ),
    );
  }
}
