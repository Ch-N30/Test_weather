import '../../core/network_service.dart';
import '../api_constants.dart';
import 'dto/city_dto.dart';
import 'dto/forecast_dto.dart';
import 'dto/weather_dto.dart';

class WeatherService {
  WeatherService(this._network, {this._apiKey = ApiConstants.apiKey});

  final NetworkService _network;
  final String _apiKey;

  Map<String, String> _parameters(String city, {int? cityId}) => {
    if (cityId == null) 'q': city else 'id': cityId.toString(),
    'appid': _apiKey,
    'units': ApiConstants.units,
    'lang': ApiConstants.language,
  };

  Future<List<CityDto>> findCities(String query) async {
    final json = await _network.get(
      ApiConstants.find,
      queryParameters: {
        ..._parameters(query),
        'type': 'like',
      },
    );

    final list = json['list'];
    if (list is! List) {
      throw const FormatException('Ожидался список городов');
    }

    return list.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Ожидался объект города');
      }
      return CityDto.fromJson(item);
    }).toList();
  }

  Future<WeatherDto> getWeather(String city, {int? cityId}) async {
    final json = await _network.get(
      ApiConstants.weather,
      queryParameters: _parameters(city, cityId: cityId),
    );
    return WeatherDto.fromJson(json);
  }

  Future<List<ForecastDto>> getForecast(String city, {int? cityId}) async {
    final json = await _network.get(
      ApiConstants.forecast,
      queryParameters: _parameters(city, cityId: cityId),
    );
    final list = json['list'];
    if (list is! List) {
      throw const FormatException('Ожидался список прогнозов');
    }
    return list.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Ожидался объект прогноза');
      }
      return ForecastDto.fromJson(item);
    }).toList();
  }
}
