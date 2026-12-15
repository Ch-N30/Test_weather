sealed class WeatherEvent {
  const WeatherEvent();
}

final class CitySelected extends WeatherEvent {
  const CitySelected(this.city);

  final String city;
}

final class RefreshRequested extends WeatherEvent {
  const RefreshRequested();
}
