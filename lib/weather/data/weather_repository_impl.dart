import 'package:dio/dio.dart';

import '../domain/entities/city_entity.dart';
import '../domain/weather_repository.dart';
import 'weather_mapper.dart';
import 'weather_service.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._service);

  final WeatherService _service;

  @override
  Future<WeatherData> getWeather(String city, {int? cityId}) {
    return _request<WeatherData>(() async {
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

  @override
  Future<List<CityEntity>> findCities(String query) {
    return _request<List<CityEntity>>(() async {
      final cities = await _service.findCities(query);
      return cities.map(WeatherMapper.city).toList();
    });
  }

  Future<T> _request<T>(Future<T> Function() request) async {
    try {
      return await request();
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
