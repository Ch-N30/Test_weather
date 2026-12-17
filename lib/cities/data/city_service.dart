import '../../core/api_constants.dart';
import '../../core/network_service.dart';
import 'dto/city_dto.dart';

class CityService {
  CityService(this._network, {String apiKey = ApiConstants.apiKey})
      : _apiKey = apiKey;

  final NetworkService _network;
  final String _apiKey;

  Future<List<CityDto>> findCities(String query) async {
    final json = await _network.get(
      ApiConstants.find,
      queryParameters: {
        'q': query,
        'appid': _apiKey,
        'units': ApiConstants.units,
        'lang': ApiConstants.language,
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
}
