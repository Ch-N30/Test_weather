import 'city_repository.dart';

class GetCityTemperatureUseCase {
  const GetCityTemperatureUseCase(this._repository);

  final CityRepository _repository;

  Future<double> call(int cityId) => _repository.getTemperature(cityId);
}
