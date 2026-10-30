import 'dart:math';

/// Gera códigos numéricos de seis dígitos que nunca repetem os informados.
class GeradorDeCodigo {
  GeradorDeCodigo([Random? aleatorio])
    : _aleatorio = aleatorio ?? Random.secure();

  final Random _aleatorio;

  String gerar(Set<String> jaUsados) {
    while (true) {
      final codigo = _aleatorio.nextInt(1000000).toString().padLeft(6, '0');
      if (!jaUsados.contains(codigo)) return codigo;
    }
  }
}
