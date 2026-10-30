enum TipoAlerta { aviso, encomenda, entrega, financeiro }

/// Item da central de notificações, derivado dos dados do app.
class Alerta {
  const Alerta({
    required this.chave,
    required this.tipo,
    required this.titulo,
    required this.detalhe,
    required this.itemId,
    this.dispensavel = false,
    this.demonstrativo = false,
  });

  /// Identifica o acontecimento: impede duplicidades e servirá para que um
  /// futuro serviço de push não envie o mesmo alerta duas vezes.
  final String chave;
  final TipoAlerta tipo;
  final String titulo;
  final String detalhe;

  /// Id do aviso, encomenda, entrega ou cobrança de origem.
  final String itemId;

  /// Sai da lista depois de visto; os demais duram enquanto a situação durar.
  final bool dispensavel;

  /// Resultado de simulação, sem origem na portaria.
  final bool demonstrativo;
}
