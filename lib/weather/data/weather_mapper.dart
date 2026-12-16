import '../domain/entities/city_entity.dart';
import '../domain/entities/hourly_forecast_entity.dart';
import '../domain/entities/weather_entity.dart';
import 'dto/city_dto.dart';
import 'dto/forecast_dto.dart';
import 'dto/weather_dto.dart';

class WeatherMapper {
  static CityEntity city(CityDto dto) => CityEntity(
    id: dto.id,
    name: dto.name,
    country: dto.country,
    temperature: dto.temperature,
  );

  static WeatherEntity current(String city, WeatherDto dto) => WeatherEntity(
    city: city,
    temperature: dto.temperature,
    description: dto.description,
    icon: dto.icon,
  );

  static HourlyForecastEntity hourly(ForecastDto dto, int timezone) {
    // Сдвигаем UTC ровно один раз. toLocal() дал бы часовой пояс телефона.
    final cityTime = dto.date.add(Duration(seconds: timezone));
    return HourlyForecastEntity(
      date: cityTime,
      temperature: dto.temperature,
      minTemperature: dto.minTemperature,
      maxTemperature: dto.maxTemperature,
      icon: dto.icon,
      description: dto.description,
    );
  }
}
