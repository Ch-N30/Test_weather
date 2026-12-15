import 'package:dio/dio.dart';

class NetworkService {
  NetworkService(this._dio, {required String baseUrl}) {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
    );
  }

  final Dio _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
    );
    final data = response.data;
    if (data is! Map<String, dynamic> || data.isEmpty) {
      throw const FormatException('Ожидался непустой JSON-объект');
    }
    return data;
  }

  void close() => _dio.close(force: true);
}
