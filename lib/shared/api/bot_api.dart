import 'package:cocolaus_bot/shared/api/api_exception.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:dio/dio.dart';

class BotApi implements IApi {
  final Dio _dio;

  /// [baseUrl] vem de `BotEnv.urlApi` (dev ou prod).
  BotApi(String baseUrl, {Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 10),
                sendTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 10),
                headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
              ),
            );

  @override
  Future<dynamic> get(String uri, {Map<String, dynamic>? queryParameters}) => _enviar(() => _dio.get(uri, queryParameters: queryParameters));

  @override
  Future<dynamic> post(String uri, {Object? data}) => _enviar(() => _dio.post(uri, data: data));

  @override
  Future<dynamic> put(String uri, {Object? data}) => _enviar(() => _dio.put(uri, data: data));

  @override
  Future<dynamic> delete(String uri) => _enviar(() => _dio.delete(uri));

  Future<dynamic> _enviar(Future<Response<dynamic>> Function() requisicao) async {
    try {
      final response = await requisicao();
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
