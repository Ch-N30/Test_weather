import 'package:bloc/bloc.dart';

import '../../domain/get_weather_use_case.dart';
import '../../../core/weather_failure.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc(this._getWeather, String city, {int? cityId})
      : _cityId = cityId,
        super(WeatherInitial(city)) {
    on<CitySelected>(
      (event, emit) => _load(event.city.trim(), event.cityId, emit),
    );
    on<RefreshRequested>((_, emit) => _load(state.city, _cityId, emit));
  }

  final GetWeatherUseCase _getWeather;
  int? _cityId;

  Future<void> _load(
    String city,
    int? cityId,
    Emitter<WeatherState> emit,
  ) async {
    if (city.isEmpty) return;
    if (state is WeatherLoading && state.city == city && _cityId == cityId) {
      return;
    }
    _cityId = cityId;
    final loading = WeatherLoading(city);
    emit(loading);

    WeatherState result;
    try {
      final report = await _getWeather(city, cityId: cityId);
      result = WeatherLoaded(report);
    } on WeatherFailure catch (failure) {
      result = WeatherError(city, failure);
    }

    // Устаревший ответ не должен перезаписывать новое состояние.
    if (!emit.isDone && identical(state, loading)) emit(result);
  }
}
