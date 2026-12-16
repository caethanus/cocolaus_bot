import 'package:cocolaus_bot/modules/dia_coca/enums/enum_status_dia_coca.dart';
import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';

/// Um dia do rodízio: quem traz a coca e em qual sexta.
class DiaCocaEntity implements IBaseEntity {
  @override
  BaseEntity base;

  /// Sempre uma sexta. Chega como meia-noite UTC: use só a parte da data
  /// (`DataUtils.formatarData`), sem converter para o horário local.
  DateTime data;

  EnumStatusDiaCoca statusDiaCoca;

  /// Posição na fila (1 = próxima sexta). Nulo para dias já fechados.
  int? posicao;

  PessoaEntity pessoa;

  DiaCocaEntity({required this.base, required this.data, required this.statusDiaCoca, this.posicao, required this.pessoa});

  bool get confirmado => statusDiaCoca == EnumStatusDiaCoca.confirmado;
}
