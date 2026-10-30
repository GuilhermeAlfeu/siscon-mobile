import 'package:siscon_mobile/core/utils/formatadores.dart';

class ItemCobranca {
  const ItemCobranca({required this.descricao, required this.valorCentavos});

  final String descricao;
  final int valorCentavos;
}

class Cobranca {
  const Cobranca({
    required this.id,
    required this.titulo,
    required this.vencimento,
    required this.cicloDias,
    required this.itens,
  });

  final String id;
  final String titulo;
  final DateTime vencimento;

  /// Tamanho do ciclo de cobrança (para a barra).
  final int cicloDias;
  final List<ItemCobranca> itens;

  int get valorCentavos =>
      itens.fold(0, (total, item) => total + item.valorCentavos);

  /// Negativo depois do vencimento.
  int diasParaVencer(DateTime agora) => diasEntre(agora, vencimento);
  bool vencida(DateTime agora) => diasParaVencer(agora) < 0;
}

class Pagamento {
  const Pagamento({
    required this.id,
    required this.referencia,
    required this.pagoEm,
    required this.valorCentavos,
  });

  final String id;

  /// Mês de referência da cobrança paga.
  final DateTime referencia;
  final DateTime pagoEm;
  final int valorCentavos;
}
