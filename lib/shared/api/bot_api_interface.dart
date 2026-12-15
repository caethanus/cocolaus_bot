/// Cliente HTTP da API do Cocolaus. Os métodos devolvem o corpo da resposta já
/// decodificado (`Map`, `List`, `String` ou `null`) e lançam `ApiException`
/// quando a API responde com erro ou não responde.
abstract class IApi {
  Future<dynamic> get(String uri, {Map<String, dynamic>? queryParameters});

  Future<dynamic> post(String uri, {Object? data});

  Future<dynamic> put(String uri, {Object? data});

  Future<dynamic> delete(String uri);
}
