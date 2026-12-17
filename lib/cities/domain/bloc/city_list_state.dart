import '../entities/city_entity.dart';

class CityListState {
  const CityListState({
    this.cities = const [],
    this.favoriteIds = const {},
  });

  final List<CityEntity> cities;
  final Set<int> favoriteIds;

  Set<int> get addedCityIds => cities.map((city) => city.id).toSet();

  List<CityEntity> get favorites =>
      cities.where((city) => favoriteIds.contains(city.id)).toList();

  List<CityEntity> get others =>
      cities.where((city) => !favoriteIds.contains(city.id)).toList();

  CityListState copyWith({
    List<CityEntity>? cities,
    Set<int>? favoriteIds,
  }) {
    return CityListState(
      cities: cities ?? this.cities,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }
}
