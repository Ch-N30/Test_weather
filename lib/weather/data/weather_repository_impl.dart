import 'package:dio/dio.dart';

import '../domain/weather_repository.dart';
import 'weather_mapper.dart';
import 'weather_service.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._service);

  final WeatherService _service;

  @override
  Future<WeatherData> getWeather(String city) async {
    try {
      final weather = await _service.getWeather(city);
      final forecast = await _service.getForecast(city);
      return (
        current: WeatherMapper.current(city, weather),
        hourly: forecast
            .map((item) => WeatherMapper.hourly(item, weather.timezone))
            .toList(),
      );
    } on FormatException {
      throw WeatherFailure.invalidData;
    } on DioException catch (error) {
      if (error.error is FormatException) throw WeatherFailure.invalidData;
      throw switch (error.response?.statusCode) {
        401 => WeatherFailure.invalidApiKey,
        404 => WeatherFailure.cityNotFound,
        429 => WeatherFailure.requestLimit,
        null => WeatherFailure.connection,
        _ => WeatherFailure.unavailable,
      };
    }
  }
}
