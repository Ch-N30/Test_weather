class DailyForecastEntity {
  const DailyForecastEntity({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.icon,
    this.description,
  });

  final DateTime date;
  final double minTemperature;
  final double maxTemperature;
  final String icon;
  final String? description;
}
