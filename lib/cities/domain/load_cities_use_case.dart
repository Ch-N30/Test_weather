import 'city_repository.dart';
import 'entities/city_list_entity.dart';

class LoadCitiesUseCase {
  const LoadCitiesUseCase(this._repository);

  final CityRepository _repository;

  Future<CityListEntity> call() => _repository.loadCities();
}
