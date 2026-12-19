import '../domain/entities/city_entity.dart';
import '../domain/entities/city_list_entity.dart';
import 'db/city_db_entity.dart';
import 'dto/city_dto.dart';

class CityMapper {
  static CityEntity city(CityDto dto) => CityEntity(
    id: dto.id,
    name: dto.name,
    country: dto.country,
    temperature: dto.temperature,
  );

  static CityListEntity fromStorage(List<CityDbEntity> rows) {
    return CityListEntity(
      cities: List.unmodifiable([
        for (final row in rows)
          CityEntity(
            id: row.id,
            name: row.name,
            country: row.country,
            temperature: row.temperature,
            isCached: true,
          ),
      ]),
      favoriteIds: Set.unmodifiable({
        for (final row in rows)
          if (row.isFavorite) row.id,
      }),
    );
  }

  static List<CityDbEntity> toStorage(CityListEntity data) => [
    for (final city in data.cities)
      CityDbEntity(
        id: city.id,
        name: city.name,
        country: city.country,
        temperature: city.temperature,
        isFavorite: data.favoriteIds.contains(city.id),
      ),
  ];
}
