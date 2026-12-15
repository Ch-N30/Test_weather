import '../../core/network_service.dart';
import '../api_constants.dart';
import 'dto/forecast_dto.dart';
import 'dto/weather_dto.dart';

class WeatherService {
  WeatherService(this._network, {this._apiKey = ApiConstants.apiKey});

  final NetworkService _network;
  final String _apiKey;

  Map<String, String> _parameters(String city) => {
    'q': city,
    'appid': _apiKey,
    'units': ApiConstants.units,
    'lang': ApiConstants.language,
  };

  Future<WeatherDto> getWeather(String city) async {
    final json = await _network.get(
      ApiConstants.weather,
      queryParameters: _parameters(city),
    );
    return WeatherDto.fromJson(json);
  }

  Future<List<ForecastDto>> getForecast(String city) async {
    final json = await _network.get(
      ApiConstants.forecast,
      queryParameters: _parameters(city),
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
