import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository_interface.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/shared/enums/enum_canais_exclusivos.dart';
import 'package:cocolaus_bot/shared/service/base_service.dart';
import 'package:nyxx/nyxx.dart';

class DiaCocaService extends BaseService<DiaCocaEntity, IDiaCocaRepository> implements IDiaCocaService {
  /// Hora da sexta-feira em que a vez passa para a próxima pessoa.
  static const horaDaTroca = 18;

  final IDiaCocaRepository _diaCocaRepository;

  final DateTime Function() _relogio;

  DiaCocaService(this._diaCocaRepository, {DateTime Function() relogio = DateTime.now}) : _relogio = relogio, super(_diaCocaRepository);

  /// A troca automática é calculada a partir das datas, então também vale para
  /// as sextas em que o bot estava desligado, e rodar de novo não pula ninguém.
  @override
  Future<List<DiaCocaEntity>> listar() async {
    final fila = await _diaCocaRepository.get();
    if (fila.isEmpty) return fila;

    // Sem data vai para o fim.
    final semData = DateTime(9999);
    fila.sort((a, b) {
      final porData = (a.data ?? semData).compareTo(b.data ?? semData);
      return porData != 0 ? porData : (a.base.criadoEm ?? semData).compareTo(b.base.criadoEm ?? semData);
    });

    final primeira = _primeiraSexta();
    final maisAntiga = fila.first.data;
    var sextasPassadas = 0;
    if (maisAntiga != null && maisAntiga.isBefore(primeira)) {
      // Em UTC para o horário de verão não encurtar a diferença em dias.
      final dias = DateTime.utc(primeira.year, primeira.month, primeira.day).difference(DateTime.utc(maisAntiga.year, maisAntiga.month, maisAntiga.day)).inDays;
      sextasPassadas = (dias / 7).ceil();
    }

    return _reagendar(_girar(fila, sextasPassadas));
  }

  @override
  Future<DiaCocaEntity?> proximo() => _mover(1);

  @override
  Future<DiaCocaEntity?> anterior() => _mover(-1);

  @override
  Future<void> removerPorNome(String nome) async {
    await _diaCocaRepository.deleteByNome(nome);
    await listar();
  }

  Future<DiaCocaEntity?> _mover(int posicoes) async {
    final fila = await listar();
    if (fila.isEmpty) return null;

    return (await _reagendar(_girar(fila, posicoes))).first;
  }

  List<DiaCocaEntity> _girar(List<DiaCocaEntity> fila, int posicoes) {
    final corte = posicoes % fila.length;
    return [...fila.sublist(corte), ...fila.sublist(0, corte)];
  }

  /// Dá uma sexta seguida para cada um, na ordem da fila.
  Future<List<DiaCocaEntity>> _reagendar(List<DiaCocaEntity> fila) async {
    final primeira = _primeiraSexta();
    var mudou = false;

    for (var i = 0; i < fila.length; i++) {
      final data = DateTime(primeira.year, primeira.month, primeira.day + 7 * i);
      if (fila[i].data != data) {
        fila[i].data = data;
        mudou = true;
      }
    }

    if (mudou) await _diaCocaRepository.atualizarDatas(fila);

    return fila;
  }

  /// Sexta de quem está com a vez: a de hoje até as 18h, depois a da semana que vem.
  DateTime _primeiraSexta() {
    final agora = _relogio();
    var dias = (DateTime.friday - agora.weekday) % 7;
    if (dias == 0 && agora.hour >= horaDaTroca) dias = 7;

    return DateTime(agora.year, agora.month, agora.day + dias);
  }

  @override
  Future<void> avisarTrazerCoca({required NyxxGateway client, String idCanalDiscord = ''}) async {
    final idCanal = idCanalDiscord.isEmpty ? EnumCanaisExclusivos.geral.id : idCanalDiscord;

    final channel = await client.channels.fetch(Snowflake.parse(idCanal));

    if (channel is! TextChannel) {
      throw StateError('O canal $idCanalDiscord não é um canal de texto.');
    }



    await channel.sendMessage(MessageBuilder(content: 'Funalo, você trará a coca hoje!'));
  }
}
