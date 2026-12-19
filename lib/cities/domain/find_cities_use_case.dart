import 'entities/city_entity.dart';
import 'city_repository.dart';

class FindCitiesUseCase {
  const FindCitiesUseCase(this._repository);

  final CityRepository _repository;

  Future<CityEntity> nearby() => _repository.findNearbyCity();

  Future<List<CityEntity>> call(String query) {
    return _repository.findCities(query);
  }
}
