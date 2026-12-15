extension DateTimeExtension on DateTime {
  /// `dd/MM/yyyy` com os campos da própria data, sem converter fuso.
  ///
  /// A `data` do dia da coca chega da API como meia-noite em UTC: convertida
  /// para o horário de Brasília, a sexta viraria quinta.
  String get formatoData => '${_doisDigitos(day)}/${_doisDigitos(month)}/$year';

  /// `dd/MM`.
  String get formatoDiaMes => '${_doisDigitos(day)}/${_doisDigitos(month)}';

  /// Mesmo dia do calendário, comparando só ano, mês e dia.
  bool mesmoDia(DateTime outra) => year == outra.year && month == outra.month && day == outra.day;

  static String _doisDigitos(int n) => n.toString().padLeft(2, '0');
}
