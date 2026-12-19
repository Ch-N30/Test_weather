import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../core/weather_failure.dart';
import '../find_cities_use_case.dart';
import '../location_failure.dart';
import 'city_search_event.dart';
import 'city_search_state.dart';

class CitySearchBloc extends Bloc<CitySearchEvent, CitySearchState> {
  CitySearchBloc(this._findCities, {String initialQuery = ''})
    : super(_inputState(initialQuery)) {
    on<CitySearchChanged>(_onSearchChanged);
    on<CitySearchRequested>(_onSearchRequested);
    on<NearbyCityRequested>(_onNearby);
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

    await _search(event.query, event.requestId, emit);
  }

  Future<void> _onNearby(
    NearbyCityRequested event,
    Emitter<CitySearchState> emit,
  ) async {
    if (state.byLocation && state.isLoading) return;
    _debounce?.cancel();
    final requestId = ++_requestId;
    emit(const CitySearchState(query: '', byLocation: true, isLoading: true));
    await _search('', requestId, emit, byLocation: true);
  }

  Future<void> _search(
    String query,
    int requestId,
    Emitter<CitySearchState> emit, {
    bool byLocation = false,
  }) async {
    CitySearchState result;
    try {
      final cities = byLocation
          ? [await _findCities.nearby()]
          : await _findCities(query);
      result = CitySearchState(
        query: query,
        byLocation: byLocation,
        results: List.unmodifiable(cities),
      );
    } on LocationFailure catch (failure) {
      final message = switch (failure) {
        LocationFailure.disabled =>
          'Включите геолокацию на устройстве или введите город.',
        LocationFailure.denied =>
          'Нет доступа к геолокации. Введите город вручную.',
        LocationFailure.deniedForever => 'Разрешите доступ к геолокации в настройках приложения или введите город.',
        LocationFailure.timeout =>
          'Не удалось получить координаты вовремя. Повторите поиск.',
        LocationFailure.unavailable =>
          'Геолокация недоступна. Введите город вручную.',
      };
      result = CitySearchState(query: query, byLocation: true, error: message);
    } on WeatherFailure catch (failure) {
      final message = switch (failure) {
        WeatherFailure.cityNotFound => null,
        WeatherFailure.invalidApiKey => 'Неверный API-ключ',
        WeatherFailure.requestLimit => 'Лимит запросов исчерпан',
        WeatherFailure.connection => 'Проверьте интернет',
        WeatherFailure.invalidData => 'Некорректный ответ сервера',
        WeatherFailure.unavailable => 'Поиск временно недоступен',
      };
      result = CitySearchState(
        query: query,
        byLocation: byLocation,
        error: message,
      );
    } catch (_) {
      result = CitySearchState(
        query: query,
        byLocation: byLocation,
        error: 'Не удалось найти города',
      );
    }

    if (isClosed || emit.isDone || requestId != _requestId) return;
    emit(result);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestId++;
    return super.close();
  }
}
