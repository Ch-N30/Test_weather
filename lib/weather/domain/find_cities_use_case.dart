import 'entities/city_entity.dart';
import 'weather_repository.dart';

class FindCitiesUseCase {
  const FindCitiesUseCase(this._repository);

  final WeatherRepository _repository;

  Future<List<CityEntity>> call(String query) {
    return _repository.findCities(query);
  }
}
