import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network_service.dart';
import 'weather/api_constants.dart';
import 'weather/data/weather_repository_impl.dart';
import 'weather/data/weather_service.dart';
import 'weather/domain/find_cities_use_case.dart';
import 'weather/domain/get_weather_use_case.dart';
import 'weather/presentation/city_list_screen.dart';

void main() {
  final network = NetworkService(Dio(), baseUrl: ApiConstants.baseUrl);
  final service = WeatherService(network);
  final repository = WeatherRepositoryImpl(service);

  runApp(
    WeatherApp(
      findCities: FindCitiesUseCase(repository),
      getWeather: GetWeatherUseCase(repository),
      initialCity: const String.fromEnvironment('OPENWEATHER_CITY').trim(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    required this.findCities,
    required this.getWeather,
    this.initialCity = '',
  });

  final FindCitiesUseCase findCities;
  final GetWeatherUseCase getWeather;
  final String initialCity;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Погода',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2467B4)),
      home: CityListScreen(
        findCities: findCities,
        getWeather: getWeather,
        initialQuery: initialCity,
      ),
    );
  }
}
