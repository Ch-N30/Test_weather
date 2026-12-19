import '../../core/weather_failure.dart';
import '../../core/weather_request.dart';
import '../domain/city_repository.dart';
import '../domain/entities/city_entity.dart';
import '../domain/entities/city_list_entity.dart';
import 'city_local_storage.dart';
import 'city_mapper.dart';
import 'city_service.dart';
import 'location_service.dart';

class CityRepositoryImpl implements CityRepository {
  const CityRepositoryImpl(
    this._service,
    this._storage, {
    this._location = const LocationService(),
  });

  final LocationService _location;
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
  Future<CityEntity> findNearbyCity() async {
    final point = await _location.current();
    final dto = await weatherRequest(
      () => _service.cityAt(point.latitude, point.longitude),
    );
    return CityMapper.city(dto);
  }

  @override
  Future<double> getTemperature(int cityId) {
    return weatherRequest(() => _service.getTemperature(cityId));
  }

  @override
  Future<List<CityEntity>> findCities(String query) async {
    final key = query.trim().toLowerCase();
    final cached = await _storage.cachedSearch(key);
    if (cached != null && cached.age < const Duration(minutes: 10)) {
      return CityMapper.fromStorage(cached.rows).cities;
    }

    try {
      final results = await weatherRequest(
        () => _service.findCities(query.trim()),
      );
      final cities = results.map(CityMapper.city).toList();
      await _storage.cacheSearch(
        key,
        CityMapper.toStorage(CityListEntity(cities: cities)),
      );
      return cities;
    } on WeatherFailure catch (failure) {
      if (cached != null && failure == WeatherFailure.connection) {
        return CityMapper.fromStorage(cached.rows).cities;
      }
      rethrow;
    }
  }
}
