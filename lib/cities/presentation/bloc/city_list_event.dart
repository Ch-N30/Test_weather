import '../../domain/entities/city_entity.dart';

sealed class CityListEvent {
  const CityListEvent();
}

final class CitySearchChanged extends CityListEvent {
  const CitySearchChanged(this.query);

  final String query;
}

// Внутреннее событие, которое BLoC отправляет после debounce.
final class CitySearchRequested extends CityListEvent {
  const CitySearchRequested(this.query, this.requestId);

  final String query;
  final int requestId;
}

final class CityAdded extends CityListEvent {
  const CityAdded(this.city);

  final CityEntity city;
}

final class CityFavoriteToggled extends CityListEvent {
  const CityFavoriteToggled(this.cityId);

  final int cityId;
}

final class CityRemoved extends CityListEvent {
  const CityRemoved(this.cityId);

  final int cityId;
}
