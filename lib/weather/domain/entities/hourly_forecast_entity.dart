class HourlyForecastEntity {
  const HourlyForecastEntity({
    required this.date,
    required this.temperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.icon,
    this.description,
  });

  /// Календарное время города для группировки и отображения.
  final DateTime date;
  final double temperature;
  final double minTemperature;
  final double maxTemperature;
  final String icon;
  final String? description;
}
