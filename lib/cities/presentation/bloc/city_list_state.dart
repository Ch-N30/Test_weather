import '../../domain/entities/city_entity.dart';

class CitySearchState {
  const CitySearchState({
    this.query = '',
    this.isLoading = false,
    this.results = const [],
    this.error,
  });

  final String query;
  final bool isLoading;
  final List<CityEntity> results;
  final String? error;
}

class CityListState {
  const CityListState({
    this.cities = const [],
    this.favoriteIds = const {},
    this.search = const CitySearchState(),
  });

  final List<CityEntity> cities;
  final Set<int> favoriteIds;
  final CitySearchState search;

  Set<int> get addedCityIds => cities.map((city) => city.id).toSet();

  List<CityEntity> get favorites =>
      cities.where((city) => favoriteIds.contains(city.id)).toList();

  List<CityEntity> get others =>
      cities.where((city) => !favoriteIds.contains(city.id)).toList();

  CityListState copyWith({
    List<CityEntity>? cities,
    Set<int>? favoriteIds,
    CitySearchState? search,
  }) {
    return CityListState(
      cities: cities ?? this.cities,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      search: search ?? this.search,
    );
  }
}
