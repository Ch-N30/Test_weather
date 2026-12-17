import '../../core/weather_request.dart';
import '../domain/weather_repository.dart';
import 'weather_mapper.dart';
import 'weather_service.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._service);

  final WeatherService _service;

  @override
  Future<WeatherData> getWeather(String city, {int? cityId}) {
    return weatherRequest<WeatherData>(() async {
      final weather = await _service.getWeather(city, cityId: cityId);
      final forecast = await _service.getForecast(city, cityId: cityId);
      return (
        current: WeatherMapper.current(city, weather),
        hourly: forecast
            .map((item) => WeatherMapper.hourly(item, weather.timezone))
            .toList(),
      );
    });
  }
}
