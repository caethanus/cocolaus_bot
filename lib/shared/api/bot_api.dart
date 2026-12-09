import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:dio/dio.dart';

class BotApi implements IApi{
  static String get _baseUrl => true ? 'http://localhost:8080/api' : 'urlProducao';

  Dio get _dio {
    final dio = Dio(
        BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 20),
            receiveTimeout: Duration(seconds: 10),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json'
            },
        )
    );

    return dio;
  }

  @override
    Future<Map<String, dynamic>> get({required String uri, Map<String, dynamic>? queryParameters}) async {
      final response = await _dio.get(uri, queryParameters: queryParameters);

      return Map<String, dynamic>.from(response.data);
    }

  @override
  Future<Map<String, dynamic>> delete({required String uri}) {
    // TODO: implement delete
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> post({required String uri, required Map<String, dynamic> data}) {
    // TODO: implement post
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> update({required String uri, required Map<String, dynamic> data}) {
    // TODO: implement update
    throw UnimplementedError();
  }
}
