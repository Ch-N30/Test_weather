import '../../core/api_constants.dart';
import '../../core/network_service.dart';
import 'dto/city_dto.dart';

class CityService {
  CityService(this._network, {this._apiKey = ApiConstants.apiKey});

  final NetworkService _network;
  final String _apiKey;

  Map<String, String> get _parameters => {
    'appid': _apiKey,
    'units': ApiConstants.units,
    'lang': ApiConstants.language,
  };

  Future<CityDto> cityAt(double latitude, double longitude) async {
    final json = await _network.get(
      ApiConstants.weather,
      queryParameters: {
        ..._parameters,
        'lat': latitude.toStringAsFixed(2),
        'lon': longitude.toStringAsFixed(2),
      },
    );
    return CityDto.fromJson(json);
  }

  Future<double> getTemperature(int cityId) async {
    final json = await _network.get(
      ApiConstants.weather,
      queryParameters: {..._parameters, 'id': cityId.toString()},
    );
    if (json case {'main': {'temp': num value}}) {
      if (value.isFinite) return value.toDouble();
    }
    throw const FormatException('Некорректная температура города');
  }

  Future<List<CityDto>> findCities(String query) async {
    final json = await _network.get(
      ApiConstants.find,
      queryParameters: {..._parameters, 'q': query, 'type': 'like'},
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
}
