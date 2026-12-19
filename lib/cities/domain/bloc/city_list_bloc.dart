import 'package:bloc/bloc.dart';

import '../../../core/weather_failure.dart';
import '../entities/city_entity.dart';
import '../entities/city_list_entity.dart';
import '../get_city_temperature_use_case.dart';
import '../load_cities_use_case.dart';
import '../save_cities_use_case.dart';
import 'city_list_event.dart';
import 'city_list_state.dart';

class CityListBloc extends Bloc<CityListEvent, CityListState> {
  CityListBloc(this._loadCities, this._saveCities, this._getTemperature)
    : super(const CityListState()) {
    on<CityListRequested>(_onListRequested);
    on<CityAdded>(_onCityAdded);
    on<CityFavoriteToggled>(_onFavoriteToggled);
    on<CityRemoved>(_onCityRemoved);
    on<CityListSaveRetried>((_, emit) => _save(emit));
    on<CityTemperaturesRequested>(_onRefresh);
  }

  final LoadCitiesUseCase _loadCities;
  final SaveCitiesUseCase _saveCities;
  final GetCityTemperatureUseCase _getTemperature;
  Future<void> _writes = Future.value();

  Future<void> _onListRequested(
    CityListRequested event,
    Emitter<CityListState> emit,
  ) async {
    if (state.status == CityListStatus.loading || state.isReady) return;
    emit(const CityListState(status: CityListStatus.loading));
    try {
      final saved = await _loadCities();
      if (isClosed || emit.isDone) return;
      emit(
        CityListState(
          status: CityListStatus.ready,
          cities: saved.cities,
          favoriteIds: saved.favoriteIds,
        ),
      );
      if (saved.cities.isNotEmpty) add(const CityTemperaturesRequested());
    } catch (_) {
      if (!isClosed && !emit.isDone) {
        emit(const CityListState(status: CityListStatus.loadFailed));
      }
    }
  }

  Future<void> _onCityAdded(
    CityAdded event,
    Emitter<CityListState> emit,
  ) async {
    if (!state.isReady || state.addedCityIds.contains(event.city.id)) return;
    emit(
      state.copyWith(cities: List.unmodifiable([...state.cities, event.city])),
    );
    if (event.city.isCached) {
      await Future.wait([_save(emit), _refreshCity(event.city, emit)]);
    } else {
      await _save(emit);
    }
  }

  Future<void> _onFavoriteToggled(
    CityFavoriteToggled event,
    Emitter<CityListState> emit,
  ) async {
    if (!state.addedCityIds.contains(event.cityId)) return;
    final favorites = {...state.favoriteIds};
    if (!favorites.remove(event.cityId)) favorites.add(event.cityId);
    emit(state.copyWith(favoriteIds: Set.unmodifiable(favorites)));
    await _save(emit);
  }

  Future<void> _onCityRemoved(
    CityRemoved event,
    Emitter<CityListState> emit,
  ) async {
    if (!state.addedCityIds.contains(event.cityId)) return;
    emit(
      state.copyWith(
        cities: List.unmodifiable(
          state.cities.where((city) => city.id != event.cityId),
        ),
        favoriteIds: Set.unmodifiable(
          {...state.favoriteIds}..remove(event.cityId),
        ),
      ),
    );
    await _save(emit);
  }

  Future<void> _save(Emitter<CityListState> emit) async {
    if (!state.isReady) return;
    final data = CityListEntity(
      cities: state.cities,
      favoriteIds: state.favoriteIds,
    );
    // Записи идут по очереди. Ошибка одной записи не блокирует следующую.
    _writes = _writes.then((_) async {
      var failed = false;
      try {
        await _saveCities(data);
      } catch (_) {
        failed = true;
      }
      if (!isClosed && !emit.isDone && state.saveFailed != failed) {
        emit(state.copyWith(saveFailed: failed));
      }
    });
    await _writes;
  }

  Future<void> _onRefresh(
    CityTemperaturesRequested event,
    Emitter<CityListState> emit,
  ) async {
    if (state.cities.isEmpty || state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    final cities = state.cities;
    try {
      // Ограничиваем параллельные запросы к OpenWeather.
      for (var i = 0; i < cities.length; i += 3) {
        if (isClosed || emit.isDone) return;
        final batch = cities.skip(i).take(3).where(state.cities.contains);
        await Future.wait(batch.map((city) => _refreshCity(city, emit)));
      }
    } finally {
      if (!isClosed && !emit.isDone) emit(state.copyWith(isRefreshing: false));
    }
  }

  Future<void> _refreshCity(
    CityEntity city,
    Emitter<CityListState> emit,
  ) async {
    CityEntity updated;
    try {
      final value = await _getTemperature(city.id);
      updated = city.withTemperature(value);
    } on WeatherFailure {
      if (city.isCached) return;
      updated = city.withTemperature(city.temperature, isCached: true);
    }

    if (isClosed || emit.isDone) return;
    // Город могли удалить и снова добавить с тем же ID, пока шёл запрос.
    final index = state.cities.indexWhere((item) => identical(item, city));
    if (index == -1) return;
    final cities = [...state.cities]..[index] = updated;
    emit(state.copyWith(cities: List.unmodifiable(cities)));
    if (updated.temperature != city.temperature) await _save(emit);
  }

  @override
  Future<void> close() async {
    await super.close();
    await _writes;
  }
}
