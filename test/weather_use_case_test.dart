import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/weather/domain/entities/hourly_forecast_entity.dart';
import 'package:weather_app/weather/domain/entities/weather_entity.dart';
import 'package:weather_app/weather/domain/get_weather_use_case.dart';
import 'package:weather_app/weather/domain/weather_repository.dart';

void main() {
  test(
    'Прогноз сортируется и группируется по пяти дням с иконкой около полудня',
    () async {
      final repository = _Forecast([
        for (var day = 6; day > 0; day--) _point(day, 21, 2, 9, 'night'),
        _point(1, 13, 1, 15, 'sun'),
        _point(1, 4, -4, 5, 'moon'),
      ]);
      final report = await GetWeatherUseCase(repository)('Омск', cityId: 42);
      expect(repository.requestedId, 42);
      expect(report.hourly.first.date.hour, 4);
      expect(report.daily.map((d) => d.date.day), [1, 2, 3, 4, 5]);
      expect(report.daily.first.minTemperature, -4);
      expect(report.daily.first.maxTemperature, 15);
      expect(report.daily.first.icon, 'sun');
    },
  );
  test('Пустой прогноз не мешает показать текущую погоду', () async {
    final report = await GetWeatherUseCase(_Forecast([]))('Омск');
    expect(report.current.city, 'Омск');
    expect(report.hourly, isEmpty);
    expect(report.daily, isEmpty);
  });
}

HourlyForecastEntity _point(
  int day,
  int hour,
  double low,
  double high,
  String icon,
) => HourlyForecastEntity(
  date: DateTime.utc(2026, 1, day, hour),
  temperature: low,
  minTemperature: low,
  maxTemperature: high,
  icon: icon,
);

class _Forecast implements WeatherRepository {
  _Forecast(this.points);
  final List<HourlyForecastEntity> points;
  int? requestedId;

  @override
  Future<WeatherData> getWeather(String city, {int? cityId}) async {
    requestedId = cityId;
    return (
      current: WeatherEntity(
        city: city,
        temperature: 1,
        description: 'Ясно',
        icon: '01d',
      ),
      hourly: points,
    );
  }
}
