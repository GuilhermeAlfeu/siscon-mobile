/// Unidade em que o morador está cadastrado.
class Unidade {
  const Unidade({
    required this.condominio,
    required this.bloco,
    required this.apartamento,
  });

  final String condominio;
  final String bloco;
  final String apartamento;

  String get descricao => '$bloco · $apartamento';
}

class Usuario {
  const Usuario({
    required this.nome,
    required this.iniciais,
    required this.unidades,
  });

  final String nome;
  final String iniciais;

  /// Lista para permitir várias unidades; hoje vale sempre a primeira.
  final List<Unidade> unidades;

  Unidade? get unidadeAtual => unidades.isEmpty ? null : unidades.first;
  String get condominio => unidadeAtual?.condominio ?? '';
  String get unidade => unidadeAtual?.descricao ?? '';
}
