import 'package:material_ui/material_ui.dart';

import '../../domain/bloc/weather_state.dart';
import 'current_weather.dart';
import 'daily_forecast.dart';
import 'hourly_forecast.dart';
import 'weather_error_view.dart';

class WeatherContent extends StatelessWidget {
  const WeatherContent(this.state, {super.key});

  final WeatherState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      WeatherInitial(city: '') => const Padding(
        padding: EdgeInsets.fromLTRB(20, 96, 20, 16),
        child: Text(
          'Укажите город, чтобы посмотреть погоду и прогноз на 5 дней',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
      WeatherInitial() || WeatherLoading() => const Padding(
        padding: EdgeInsets.only(top: 120),
        child: Center(child: CircularProgressIndicator()),
      ),
      WeatherError(:final failure) => WeatherErrorView(failure),
      WeatherLoaded(:final report) => Column(
        children: [
          CurrentWeather(report.current),
          if (report.hourly.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Прогноз пока недоступен'),
            )
          else ...[
            HourlyForecast(report.hourly),
            const SizedBox(height: 14),
            DailyForecast(report.daily),
          ],
        ],
      ),
    };
  }
}
