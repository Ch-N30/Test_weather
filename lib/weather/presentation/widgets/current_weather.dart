import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_entity.dart';
import 'weather_icon.dart';

class CurrentWeather extends StatelessWidget {
  const CurrentWeather(this.current, {super.key});
  final WeatherEntity current;

  @override
  Widget build(BuildContext context) {
    final description = current.description;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 20),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: Text(
                    '${current.temperature.round()}°',
                    style: const TextStyle(
                      fontSize: 92,
                      height: 1.08,
                      letterSpacing: -5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  description.isEmpty
                      ? ''
                      : description[0].toUpperCase() + description.substring(1),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: ExcludeSemantics(
              child: FittedBox(child: WeatherIcon(current.icon, size: 148)),
            ),
          ),
        ],
      ),
    );
  }
}
