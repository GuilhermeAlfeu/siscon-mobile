enum TipoAlerta { aviso, encomenda, financeiro }

/// Item da central de notificações, derivado dos dados do app.
class Alerta {
  const Alerta({
    required this.tipo,
    required this.titulo,
    required this.detalhe,
    required this.itemId,
  });

  final TipoAlerta tipo;
  final String titulo;
  final String detalhe;

  /// Id do aviso, encomenda ou cobrança de origem.
  final String itemId;
}
