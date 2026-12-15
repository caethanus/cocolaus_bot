import 'package:cocolaus_bot/shared/api/api_exception.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository_interface.dart';

/// Leitura de um recurso da API (`GET <endpoint>` e `GET <endpoint>/<id>`).
abstract class BaseReadRepository<E extends IBaseEntity> implements IBaseReadRepository<E> {
  final IApi api;

  BaseReadRepository(this.api);

  /// Rota do recurso na API. Ex.: `/pessoas`.
  String get endpoint;

  E fromMap(Map<String, dynamic> map);

  BaseEntity baseFromMap(Map<String, dynamic> map) => BaseEntity(
        id: map['id'] as String,
        criadoEm: dataOuNulo(map['criadoEm']),
        atualizadoEm: dataOuNulo(map['atualizadoEm']),
        deletadoEm: dataOuNulo(map['deletadoEm']),
      );

  /// Campos nulos ficam de fora: a API preenche (o `criadoEm`, por exemplo).
  Map<String, dynamic> baseToMap(BaseEntity base) => {
        'id': base.id,
        if (base.criadoEm != null) 'criadoEm': base.criadoEm!.toUtc().toIso8601String(),
        if (base.atualizadoEm != null) 'atualizadoEm': base.atualizadoEm!.toUtc().toIso8601String(),
        if (base.deletadoEm != null) 'deletadoEm': base.deletadoEm!.toUtc().toIso8601String(),
      };

  /// A API manda as datas em ISO 8601 UTC.
  static DateTime? dataOuNulo(Object? valor) => valor == null ? null : DateTime.parse(valor as String);

  E umFromJson(dynamic json) => fromMap(Map<String, dynamic>.from(json as Map));

  List<E> listaFromJson(dynamic json) => (json as List).map(umFromJson).toList();

  /// Monta `<endpoint>/<partes...>` com cada parte codificada para a URL.
  String rota([List<String> partes = const []]) => [endpoint, ...partes.map(Uri.encodeComponent)].join('/');

  /// `GET` de um registro; 404 vira `null`.
  Future<E?> buscarOuNulo(String uri) async {
    try {
      return umFromJson(await api.get(uri));
    } on ApiException catch (e) {
      if (e.naoEncontrado) return null;
      rethrow;
    }
  }

  @override
  Future<List<E>> getAll() async => listaFromJson(await api.get(endpoint));

  @override
  Future<E?> getById(String id) => buscarOuNulo(rota([id]));
}
