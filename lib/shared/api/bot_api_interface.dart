abstract class IApi {
  Future<Map<String, dynamic>> get({required String uri, Map<String, dynamic>? queryParameters});

  Future<Map<String, dynamic>> post({required String uri, required Map<String, dynamic> data});

  Future<Map<String, dynamic>> update({required String uri, required Map<String, dynamic> data});

  Future<Map<String, dynamic>> delete({required String uri});
}