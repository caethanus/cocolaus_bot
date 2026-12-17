/// Erro ao chamar a API, já com a mensagem pronta para mostrar no Discord.
class ApiException implements Exception {
  final String message;

  /// Status HTTP da resposta. Nulo quando a API não respondeu (fora do ar, timeout).
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException(${statusCode ?? 'sem resposta'}): $message';
}
