import 'package:dio/dio.dart';

import 'weather_failure.dart';

// Единая обработка ошибок для обеих фич OpenWeather.
Future<T> weatherRequest<T>(Future<T> Function() request) async {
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
