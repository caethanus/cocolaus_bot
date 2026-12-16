import 'package:cocolaus_bot/config/env/bot_env.dart';
import 'package:cocolaus_bot/shared/api/api_exception.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:dio/dio.dart';

class BotApi implements IApi {
  static const _urlDev = 'http://localhost:8080';

  /// Nome do container da API na rede Docker "cocolaus" (docker-compose.prod.yml da API).
  static const _urlProd = 'http://cocolaus_api_prod:8080';

  static String get baseUrl => BotEnv.producao ? _urlProd : _urlDev;

  final Dio _dio;

  BotApi({Dio? dio})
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
      throw _tratarErro(e);
    }
  }

  ApiException _tratarErro(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException('Tempo de conexão com a API excedido, tenta de novo daqui a pouco.');
      case DioExceptionType.connectionError:
        return const ApiException('Não foi possível conectar com a API da coca no momento.');
      case DioExceptionType.badCertificate:
        return const ApiException('Certificado da API inválido.');
      case DioExceptionType.badResponse:
        return ApiException(_mensagemDaResposta(e.response), statusCode: e.response?.statusCode);
      case DioExceptionType.cancel:
        return const ApiException('Requisição cancelada!');
      case DioExceptionType.unknown:
        return ApiException('Erro desconhecido ao chamar a API: ${e.message ?? e.error}');
    }
  }

  /// A API responde os erros como `{"message": "..."}`.
  String _mensagemDaResposta(Response<dynamic>? response) {
    final data = response?.data;
    if (data is Map) {
      final titulo = data['title'] ?? data['message'] ?? 'Erro na requisição';
      final errors = data['errors'];
      final detalhe = errors is Map && errors['messages'] is List ? (errors['messages'] as List).join(', ') : '';
      return detalhe.isEmpty ? '$titulo' : '$titulo\n$detalhe';
    }
    return 'Erro HTTP ${response?.statusCode}: ${response?.statusMessage}';
  }
}
