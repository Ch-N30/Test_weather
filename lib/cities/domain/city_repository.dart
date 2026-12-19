import 'entities/city_entity.dart';
import 'entities/city_list_entity.dart';

abstract interface class CityRepository {
  Future<CityEntity> findNearbyCity();
  Future<List<CityEntity>> findCities(String query);
  Future<CityListEntity> loadCities();
  Future<void> saveCities(CityListEntity data);
  Future<double> getTemperature(int cityId);
}
