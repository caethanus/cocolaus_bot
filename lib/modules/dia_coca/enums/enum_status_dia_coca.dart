/// Mesmos valores do `status` da API (`0` pendente, `1` confirmado...).
enum EnumStatusDiaCoca {
  pendente(0, 'Pendente'),
  confirmado(1, 'Confirmado'),
  passado(2, 'Passado'),
  pulado(3, 'Pulado');

  final int value;
  final String description;

  const EnumStatusDiaCoca(this.value, this.description);

  static EnumStatusDiaCoca fromValue(int value) => values.firstWhere((e) => e.value == value, orElse: () => EnumStatusDiaCoca.pendente);
}
