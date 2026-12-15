/// Campos comuns de todo registro da API (`base` no JSON).
class BaseEntity {
  /// UUID gerado pelo banco. Vazio em registro novo, ainda não salvo.
  String id;

  DateTime? criadoEm;

  DateTime? atualizadoEm;

  DateTime? deletadoEm;

  BaseEntity({required this.id, this.criadoEm, this.atualizadoEm, this.deletadoEm});

  /// Registro que ainda não existe na API: sem id, o banco gera o UUID.
  factory BaseEntity.novo() => BaseEntity(id: '');
}
