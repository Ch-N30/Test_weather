import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../core/weather_failure.dart';
import '../../domain/entities/city_entity.dart';
import '../../domain/find_cities_use_case.dart';
import 'city_list_event.dart';
import 'city_list_state.dart';

class CityListBloc extends Bloc<CityListEvent, CityListState> {
  CityListBloc(this._findCities, {String initialQuery = ''})
      : super(
          CityListState(
            search: CitySearchState(
              query: initialQuery.trim(),
              isLoading: initialQuery.trim().length >= 2,
            ),
          ),
        ) {
    on<CitySearchChanged>(_onSearchChanged);
    on<CitySearchRequested>(_onSearchRequested);
    on<CityAdded>(_onCityAdded);
    on<CityFavoriteToggled>(_onFavoriteToggled);
    on<CityRemoved>(_onCityRemoved);

    if (initialQuery.trim().isNotEmpty) {
      add(CitySearchChanged(initialQuery));
    }
  }

  final FindCitiesUseCase _findCities;
  Timer? _debounce;
  int _requestId = 0;

  void _onSearchChanged(
    CitySearchChanged event,
    Emitter<CityListState> emit,
  ) {
    _debounce?.cancel();
    final query = event.query.trim();
    final requestId = ++_requestId;

    emit(state.copyWith(
      search: CitySearchState(
        query: query,
        isLoading: query.length >= 2,
      ),
    ));

    if (query.length < 2 || isClosed) return;

    // Поиск запускается отдельным событием после паузы ввода.
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!isClosed) add(CitySearchRequested(query, requestId));
    });
  }

  Future<void> _onSearchRequested(
    CitySearchRequested event,
    Emitter<CityListState> emit,
  ) async {
    if (isClosed || event.requestId != _requestId) return;

    try {
      final results = await _findCities(event.query);

      // За время ожидания мог измениться запрос или закрыться BLoC.
      if (isClosed || emit.isDone || event.requestId != _requestId) return;

      emit(state.copyWith(
        search: CitySearchState(
          query: event.query,
          results: List<CityEntity>.unmodifiable(results),
        ),
      ));
    } on WeatherFailure catch (failure) {
      if (isClosed || emit.isDone || event.requestId != _requestId) return;

      final message = switch (failure) {
        WeatherFailure.cityNotFound => null,
        WeatherFailure.invalidApiKey => 'Неверный API-ключ',
        WeatherFailure.requestLimit => 'Лимит запросов исчерпан',
        WeatherFailure.connection => 'Проверьте интернет',
        WeatherFailure.invalidData => 'Некорректный ответ сервера',
        WeatherFailure.unavailable => 'Поиск временно недоступен',
      };

      emit(state.copyWith(
        search: CitySearchState(query: event.query, error: message),
      ));
    } catch (_) {
      if (isClosed || emit.isDone || event.requestId != _requestId) return;

      emit(state.copyWith(
        search: CitySearchState(
          query: event.query,
          error: 'Не удалось найти города',
        ),
      ));
    }
  }

  void _onCityAdded(CityAdded event, Emitter<CityListState> emit) {
    if (state.cities.any((city) => city.id == event.city.id)) return;

    // Старый ответ поиска не должен вернуть уже закрытые подсказки.
    _debounce?.cancel();
    _requestId++;

    emit(state.copyWith(
      cities: List<CityEntity>.unmodifiable([...state.cities, event.city]),
      search: const CitySearchState(),
    ));
  }

  void _onFavoriteToggled(
    CityFavoriteToggled event,
    Emitter<CityListState> emit,
  ) {
    if (!state.cities.any((city) => city.id == event.cityId)) return;

    final favorites = {...state.favoriteIds};
    if (!favorites.remove(event.cityId)) {
      favorites.add(event.cityId);
    }

    emit(state.copyWith(favoriteIds: Set<int>.unmodifiable(favorites)));
  }

  void _onCityRemoved(CityRemoved event, Emitter<CityListState> emit) {
    final cities = state.cities
        .where((city) => city.id != event.cityId)
        .toList();
    final favorites = {...state.favoriteIds}..remove(event.cityId);

    emit(state.copyWith(
      cities: List<CityEntity>.unmodifiable(cities),
      favoriteIds: Set<int>.unmodifiable(favorites),
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestId++;
    return super.close();
  }
}
