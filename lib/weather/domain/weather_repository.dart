import 'entities/hourly_forecast_entity.dart';
import 'entities/weather_entity.dart';

typedef WeatherData = ({
  WeatherEntity current,
  List<HourlyForecastEntity> hourly,
});

abstract interface class WeatherRepository {
  Future<WeatherData> getWeather(String city);
}

enum WeatherFailure implements Exception {
  cityNotFound,
  invalidApiKey,
  requestLimit,
  connection,
  invalidData,
  unavailable,
}
