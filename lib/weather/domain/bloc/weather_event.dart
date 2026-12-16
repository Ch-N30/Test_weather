sealed class WeatherEvent {
  const WeatherEvent();
}

final class CitySelected extends WeatherEvent {
  const CitySelected(this.city, {this.cityId});

  final String city;
  final int? cityId;
}

final class RefreshRequested extends WeatherEvent {
  const RefreshRequested();
}
