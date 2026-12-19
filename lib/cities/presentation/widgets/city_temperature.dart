import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city_entity.dart';

class CityTemperature extends StatelessWidget {
  const CityTemperature(this.city, {super.key});

  final CityEntity city;

  static Color _temperatureColor(double value) {
    const cold = Color(0xFF1854B7);
    const mild = Color(0xFF00756B);
    const warm = Color(0xFFAC5104);
    const hot = Color(0xFFC32D32);
    final t = value.clamp(-15.0, 35.0);
    if (t <= 10) return Color.lerp(cold, mild, (t + 15) / 25)!;
    if (t <= 22) return Color.lerp(mild, warm, (t - 10) / 12)!;
    return Color.lerp(warm, hot, (t - 22) / 13)!;
  }

  @override
  Widget build(BuildContext context) {
    final cached = city.isCached;
    final color = cached
        ? const Color(0xFF5F6978)
        : _temperatureColor(city.temperature);
    final label = cached ? 'Сохранённая температура' : 'Текущая температура';
    final degrees = city.temperature.round();
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cached) ...[
              Icon(Icons.schedule_rounded, color: color, size: 15),
              const SizedBox(width: 5),
            ],
            Text(
              '$degrees°',
              semanticsLabel: '$label, $degrees °C',
              style: TextStyle(
                color: color,
                fontSize: 21,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
