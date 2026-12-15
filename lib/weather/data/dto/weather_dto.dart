class WeatherDto {
  const WeatherDto({
    required this.temperature,
    required this.description,
    required this.icon,
    required this.timezone,
  });

  final double temperature;
  final String description;
  final String icon;
  final int timezone;

  factory WeatherDto.fromJson(Map<String, dynamic> json) {
    if (json case {
      'main': {'temp': num temperature},
      'weather': [
        {'description': String description, 'icon': String icon},
        ...,
      ],
      'timezone': int timezone,
    }) {
      if (!temperature.isFinite || timezone.abs() > Duration.secondsPerDay) {
        throw const FormatException(
          'Некорректная температура или часовой пояс',
        );
      }
      return WeatherDto(
        temperature: temperature.toDouble(),
        description: description,
        icon: icon,
        timezone: timezone,
      );
    }
    throw const FormatException('Неверные данные текущей погоды');
  }
}
