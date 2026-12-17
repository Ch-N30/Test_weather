import 'package:bloc/bloc.dart';

import '../entities/city_entity.dart';
import 'city_list_event.dart';
import 'city_list_state.dart';

class CityListBloc extends Bloc<CityListEvent, CityListState> {
  CityListBloc() : super(const CityListState()) {
    on<CityAdded>(_onCityAdded);
    on<CityFavoriteToggled>(_onFavoriteToggled);
    on<CityRemoved>(_onCityRemoved);
  }

  void _onCityAdded(CityAdded event, Emitter<CityListState> emit) {
    if (state.cities.any((city) => city.id == event.city.id)) return;

    emit(state.copyWith(
      cities: List<CityEntity>.unmodifiable([...state.cities, event.city]),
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
}
