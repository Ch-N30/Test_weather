import '../domain/entities/city_entity.dart';
import 'dto/city_dto.dart';

class CityMapper {
  static CityEntity city(CityDto dto) => CityEntity(
    id: dto.id,
    name: dto.name,
    country: dto.country,
    temperature: dto.temperature,
  );
}
