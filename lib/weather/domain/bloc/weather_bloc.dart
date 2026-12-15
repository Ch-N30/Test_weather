import 'package:bloc/bloc.dart';

import '../get_weather_use_case.dart';
import '../weather_repository.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc(this._getWeather, String city) : super(WeatherInitial(city)) {
    on<CitySelected>((event, emit) => _load(event.city.trim(), emit));
    on<RefreshRequested>((_, emit) => _load(state.city, emit));
  }

  final GetWeatherUseCase _getWeather;

  Future<void> _load(String city, Emitter<WeatherState> emit) async {
    if (city.isEmpty) return;
    if (state is WeatherLoading && state.city == city) return;
    final loading = WeatherLoading(city);
    emit(loading);

    WeatherState result;
    try {
      final report = await _getWeather(city);
      result = WeatherLoaded(report);
    } on WeatherFailure catch (failure) {
      result = WeatherError(city, failure);
    }

    // При возврате в тот же город у новой загрузки будет свой объект.
    if (!emit.isDone && identical(state, loading)) emit(result);
  }
}
