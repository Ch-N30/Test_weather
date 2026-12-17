import '../../core/weather_request.dart';
import '../domain/city_repository.dart';
import '../domain/entities/city_entity.dart';
import '../domain/entities/city_list_entity.dart';
import 'city_local_storage.dart';
import 'city_mapper.dart';
import 'city_service.dart';

class CityRepositoryImpl implements CityRepository {
  const CityRepositoryImpl(this._service, this._storage);

  final CityService _service;
  final CityLocalStorage _storage;

  @override
  Future<CityListEntity> loadCities() async {
    return CityMapper.fromStorage(await _storage.load());
  }

  @override
  Future<void> saveCities(CityListEntity data) {
    return _storage.save(CityMapper.toStorage(data));
  }

  @override
  Future<double> getTemperature(int cityId) {
    return weatherRequest(() => _service.getTemperature(cityId));
  }

  @override
  Future<List<CityEntity>> findCities(String query) {
    return weatherRequest<List<CityEntity>>(() async {
      final cities = await _service.findCities(query);
      return cities.map(CityMapper.city).toList();
    });
  }
}
