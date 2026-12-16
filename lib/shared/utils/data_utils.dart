/// Padrão de datas do bot: tudo é `DateTime` no código. A API manda e recebe
/// as datas em ISO 8601 UTC.
abstract final class DataUtils {
  /// Valor vindo da API (`String` ISO 8601) para `DateTime`.
  static DateTime? paraDateTime(Object? valor) {
    return switch (valor) {
      null => null,
      DateTime data => data,
      String texto => DateTime.parse(texto),
      _ => throw ArgumentError.value(valor, 'valor', 'Data em formato não suportado'),
    };
  }

  static DateTime paraDateTimeObrigatorio(Object? valor) => paraDateTime(valor) ?? (throw ArgumentError.notNull('data'));

  /// `DateTime` para o formato que a API espera (ISO 8601 em UTC).
  static String? paraApi(DateTime? data) => data?.toUtc().toIso8601String();

  /// `dd/MM/yyyy` com os campos da própria data, sem converter fuso: a `data`
  /// do dia da coca chega como meia-noite UTC e, convertida para Brasília, a
  /// sexta viraria quinta.
  static String formatarData(DateTime data) => '${_dois(data.day)}/${_dois(data.month)}/${data.year}';

  /// `dd/MM`, mesma regra de [formatarData].
  static String formatarDiaMes(DateTime data) => '${_dois(data.day)}/${_dois(data.month)}';

  static String _dois(int n) => n.toString().padLeft(2, '0');
}
