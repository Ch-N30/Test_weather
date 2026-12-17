import '../../domain/get_weather_use_case.dart';
import '../../../core/weather_failure.dart';

sealed class WeatherState {
  const WeatherState(this.city);
  final String city;
}

class WeatherInitial extends WeatherState {
  const WeatherInitial(super.city);
}

class WeatherLoading extends WeatherState {
  const WeatherLoading(super.city);
}

class WeatherLoaded extends WeatherState {
  WeatherLoaded(this.report) : super(report.current.city);
  final WeatherReport report;
}

class WeatherError extends WeatherState {
  const WeatherError(super.city, this.failure);
  final WeatherFailure failure;
}
