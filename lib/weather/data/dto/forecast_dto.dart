class ForecastDto {
  const ForecastDto({
    required this.date,
    required this.temperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.icon,
    this.description,
  });

  final DateTime date;
  final double temperature;
  final double minTemperature;
  final double maxTemperature;
  final String icon;
  final String? description;

  factory ForecastDto.fromJson(Map<String, dynamic> json) {
    if (json case {
      'dt': int seconds,
      'main': Map<String, dynamic> main,
      'weather': [Map<String, dynamic> condition, ...],
    }) {
      final icon = condition['icon'];
      final description = condition['description'];
      if (icon is! String) throw const FormatException('Нет кода иконки');
      final temp = main['temp'];
      // У отдельной точки API может не быть границ диапазона.
      final min = main['temp_min'] ?? temp;
      final max = main['temp_max'] ?? temp;
      if (temp is! num ||
          min is! num ||
          max is! num ||
          min > max ||
          !temp.isFinite ||
          !min.isFinite ||
          !max.isFinite) {
        throw const FormatException('Некорректная температура прогноза');
      }
      return ForecastDto(
        date: _parseDate(seconds),
        temperature: temp.toDouble(),
        minTemperature: min.toDouble(),
        maxTemperature: max.toDouble(),
        icon: icon,
        description: description is String ? description : null,
      );
    }
    throw const FormatException('Неверные данные прогноза');
  }

  static DateTime _parseDate(int seconds) {
    try {
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
    } on RangeError {
      throw const FormatException('Некорректная дата прогноза');
    }
  }
}
