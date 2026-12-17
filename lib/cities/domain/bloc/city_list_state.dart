import '../entities/city_entity.dart';

enum CityListStatus { initial, loading, ready, loadFailed }

class CityListState {
  const CityListState({
    this.status = CityListStatus.initial,
    this.isRefreshing = false,
    this.saveFailed = false,
    this.cities = const [],
    this.favoriteIds = const {},
  });

  final List<CityEntity> cities;
  final Set<int> favoriteIds;
  final CityListStatus status;
  final bool isRefreshing;
  final bool saveFailed;

  bool get isReady => status == CityListStatus.ready;

  Set<int> get addedCityIds => cities.map((city) => city.id).toSet();

  List<CityEntity> get favorites =>
      cities.where((city) => favoriteIds.contains(city.id)).toList();

  List<CityEntity> get others =>
      cities.where((city) => !favoriteIds.contains(city.id)).toList();

  CityListState copyWith({
    List<CityEntity>? cities,
    Set<int>? favoriteIds,
    bool? isRefreshing,
    bool? saveFailed,
  }) {
    return CityListState(
      status: status,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      saveFailed: saveFailed ?? this.saveFailed,
      cities: cities ?? this.cities,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }
}
