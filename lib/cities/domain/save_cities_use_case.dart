import 'city_repository.dart';
import 'entities/city_list_entity.dart';

class SaveCitiesUseCase {
  const SaveCitiesUseCase(this._repository);

  final CityRepository _repository;

  Future<void> call(CityListEntity data) => _repository.saveCities(data);
}
