import 'city_entity.dart';

class CityListEntity {
  const CityListEntity({this.cities = const [], this.favoriteIds = const {}});

  final List<CityEntity> cities;
  final Set<int> favoriteIds;
}
