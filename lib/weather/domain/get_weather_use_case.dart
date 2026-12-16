import 'dart:math';

import 'entities/daily_forecast_entity.dart';
import 'entities/hourly_forecast_entity.dart';
import 'entities/weather_entity.dart';
import 'weather_repository.dart';

typedef WeatherReport = ({
  WeatherEntity current,
  List<HourlyForecastEntity> hourly,
  List<DailyForecastEntity> daily,
});

class GetWeatherUseCase {
  const GetWeatherUseCase(this._repository);

  final WeatherRepository _repository;

  Future<WeatherReport> call(String city, {int? cityId}) async {
    final data = await _repository.getWeather(city, cityId: cityId);
    final hourly = [...data.hourly]..sort((a, b) => a.date.compareTo(b.date));
    final byDay = <DateTime, List<HourlyForecastEntity>>{};
    for (final item in hourly) {
      final date = item.date;
      final day = DateTime.utc(date.year, date.month, date.day);
      (byDay[day] ??= []).add(item);
    }

    return (
      current: data.current,
      hourly: hourly,
      daily: byDay.values.take(5).map(_summarizeDay).toList(),
    );
  }

  DailyForecastEntity _summarizeDay(List<HourlyForecastEntity> items) {
    final first = items.first.date;
    final day = DateTime.utc(first.year, first.month, first.day);
    final noon = day.add(const Duration(hours: 12));
    int minutesToNoon(HourlyForecastEntity item) =>
        item.date.difference(noon).inMinutes.abs();

    // Берём значок ближайшей к полудню точки, а температуры — со всех точек.
    final closest = items.reduce(
      (a, b) => minutesToNoon(a) <= minutesToNoon(b) ? a : b,
    );
    return DailyForecastEntity(
      date: day,
      minTemperature: items.map((item) => item.minTemperature).reduce(min),
      maxTemperature: items.map((item) => item.maxTemperature).reduce(max),
      icon: closest.icon,
      description: closest.description,
    );
  }
}
