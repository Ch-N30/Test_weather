sealed class CitySearchEvent {
  const CitySearchEvent();
}

final class CitySearchChanged extends CitySearchEvent {
  const CitySearchChanged(this.query);

  final String query;
}

final class NearbyCityRequested extends CitySearchEvent {
  const NearbyCityRequested();
}

// Внутреннее событие, которое BLoC отправляет после паузы ввода.
final class CitySearchRequested extends CitySearchEvent {
  const CitySearchRequested(this.query, this.requestId);

  final String query;
  final int requestId;
}
