import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cities/data/city_local_storage.dart';
import 'cities/data/city_repository_impl.dart';
import 'cities/data/city_service.dart';
import 'cities/domain/bloc/city_list_bloc.dart';
import 'cities/domain/bloc/city_list_event.dart';
import 'cities/domain/bloc/city_search_bloc.dart';
import 'cities/domain/city_repository.dart';
import 'cities/domain/entities/city_entity.dart';
import 'cities/domain/find_cities_use_case.dart';
import 'cities/domain/get_city_temperature_use_case.dart';
import 'cities/domain/load_cities_use_case.dart';
import 'cities/domain/save_cities_use_case.dart';
import 'cities/presentation/city_list_screen.dart';
import 'core/api_constants.dart';
import 'core/network_service.dart';
import 'weather/data/weather_repository_impl.dart';
import 'weather/data/weather_service.dart';
import 'weather/domain/bloc/weather_bloc.dart';
import 'weather/domain/bloc/weather_event.dart';
import 'weather/domain/get_weather_use_case.dart';
import 'weather/presentation/weather_screen.dart';

void main() => runWeatherApp();

void runWeatherApp({String apiKey = ApiConstants.apiKey}) {
  WidgetsFlutterBinding.ensureInitialized();
  final network = NetworkService(Dio(), baseUrl: ApiConstants.baseUrl);
  final cityRepository = CityRepositoryImpl(
    CityService(network, apiKey: apiKey),
    CityLocalStorage(SharedPreferencesAsync()),
  );
  final weatherRepository = WeatherRepositoryImpl(
    WeatherService(network, apiKey: apiKey),
  );

  runApp(
    WeatherApp(
      cityRepository: cityRepository,
      getWeather: GetWeatherUseCase(weatherRepository),
      initialCity: const String.fromEnvironment('OPENWEATHER_CITY').trim(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    required this.cityRepository,
    required this.getWeather,
    this.initialCity = '',
  });

  final CityRepository cityRepository;
  final GetWeatherUseCase getWeather;
  final String initialCity;

  // Связываем две фичи на уровне приложения.
  void _openWeather(BuildContext context, CityEntity city) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              WeatherBloc(getWeather, city.name, cityId: city.id)
                ..add(const RefreshRequested()),
          child: const WeatherScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Погода',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2467B4)),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CityListBloc(
              LoadCitiesUseCase(cityRepository),
              SaveCitiesUseCase(cityRepository),
              GetCityTemperatureUseCase(cityRepository),
            )..add(const CityListRequested()),
          ),
          BlocProvider(
            create: (context) {
              // Поле поиска появляется после восстановления списка.
              final cities = context.read<CityListBloc>().state.cities;
              return CitySearchBloc(
                FindCitiesUseCase(cityRepository),
                initialQuery: cities.isEmpty ? initialCity : '',
              );
            },
          ),
        ],
        child: CityListScreen(onCitySelected: _openWeather),
      ),
    );
  }
}
