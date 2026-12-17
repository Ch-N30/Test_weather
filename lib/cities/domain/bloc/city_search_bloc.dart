import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../core/weather_failure.dart';
import '../find_cities_use_case.dart';
import 'city_search_event.dart';
import 'city_search_state.dart';

class CitySearchBloc extends Bloc<CitySearchEvent, CitySearchState> {
  CitySearchBloc(this._findCities, {String initialQuery = ''})
    : super(_inputState(initialQuery)) {
    on<CitySearchChanged>(_onSearchChanged);
    on<CitySearchRequested>(_onSearchRequested);
    _scheduleSearch();
  }

  final FindCitiesUseCase _findCities;
  Timer? _debounce;
  int _requestId = 0;

  static CitySearchState _inputState(String input) {
    final query = input.trim();
    return CitySearchState(query: query, isLoading: query.length >= 2);
  }

  void _onSearchChanged(
    CitySearchChanged event,
    Emitter<CitySearchState> emit,
  ) {
    emit(_inputState(event.query));
    _scheduleSearch();
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    // Даже очистка поля делает ответ предыдущего запроса неактуальным.
    final requestId = ++_requestId;
    if (!state.isLoading || isClosed) return;

    final query = state.query;
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!isClosed) add(CitySearchRequested(query, requestId));
    });
  }

  Future<void> _onSearchRequested(
    CitySearchRequested event,
    Emitter<CitySearchState> emit,
  ) async {
    if (isClosed || event.requestId != _requestId) return;

    CitySearchState result;
    try {
      final cities = await _findCities(event.query);
      result = CitySearchState(
        query: event.query,
        results: List.unmodifiable(cities),
      );
    } on WeatherFailure catch (failure) {
      final message = switch (failure) {
        WeatherFailure.cityNotFound => null,
        WeatherFailure.invalidApiKey => 'Неверный API-ключ',
        WeatherFailure.requestLimit => 'Лимит запросов исчерпан',
        WeatherFailure.connection => 'Проверьте интернет',
        WeatherFailure.invalidData => 'Некорректный ответ сервера',
        WeatherFailure.unavailable => 'Поиск временно недоступен',
      };
      result = CitySearchState(query: event.query, error: message);
    } catch (_) {
      result = CitySearchState(
        query: event.query,
        error: 'Не удалось найти города',
      );
    }

    if (isClosed || emit.isDone || event.requestId != _requestId) return;
    emit(result);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestId++;
    return super.close();
  }
}
