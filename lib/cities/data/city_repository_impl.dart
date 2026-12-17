import '../../core/weather_request.dart';
import '../domain/city_repository.dart';
import '../domain/entities/city_entity.dart';
import 'city_mapper.dart';
import 'city_service.dart';

class CityRepositoryImpl implements CityRepository {
  const CityRepositoryImpl(this._service);

  final CityService _service;

  @override
  Future<List<CityEntity>> findCities(String query) {
    return weatherRequest<List<CityEntity>>(() async {
      final cities = await _service.findCities(query);
      return cities.map(CityMapper.city).toList();
    });
  }
}
