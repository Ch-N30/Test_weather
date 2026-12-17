import '../entities/city_entity.dart';

sealed class CityListEvent {
  const CityListEvent();
}

final class CityListRequested extends CityListEvent {
  const CityListRequested();
}

final class CityTemperaturesRequested extends CityListEvent {
  const CityTemperaturesRequested();
}

final class CityListSaveRetried extends CityListEvent {
  const CityListSaveRetried();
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
