import 'package:dio/dio.dart';

/// Erro ao chamar a API: resposta 4xx/5xx ou falha de conexão.
class ApiException implements Exception {
  /// Status HTTP. Nulo quando a API não respondeu (fora do ar, timeout).
  final int? statusCode;

  final String message;

  const ApiException(this.statusCode, this.message);

  bool get semConexao => statusCode == null;

  bool get naoEncontrado => statusCode == 404;

  bool get conflito => statusCode == 409;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return ApiException(null, 'Sem resposta da API (${e.type.name}): ${e.message ?? e.error}');
    }

    return ApiException(response.statusCode, _mensagem(response.data) ?? 'Erro ${response.statusCode} na API');
  }

  /// A API responde 400 em JSON (`{"message": ...}`) e 404/409 em texto puro.
  static String? _mensagem(dynamic data) {
    if (data is Map && data['message'] is String) return data['message'] as String;
    if (data is String && data.trim().isNotEmpty) return data.trim();

    return null;
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
