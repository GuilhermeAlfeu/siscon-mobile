import 'package:flutter/foundation.dart';

import 'package:siscon_mobile/data/models/models.dart';

/// Registro de entregas, separado do restante do `AppStore`.
///
/// O morador só registra e cancela; confirmar o recebimento é da portaria.
/// Sem login, isso vale apenas para o perfil escolhido na demonstração.
mixin EstadoDeEntregas on ChangeNotifier {
  DateTime get agora;
  Usuario get usuario;
  PerfilDeAcesso get perfilAtivo;
  String novoId(String prefixo);

  List<Entrega> entregas = [];
  RegrasDeRecebimento regrasDeRecebimento = const RegrasDeRecebimento(
    modalidade: ModalidadeDeRecebimento.somentePortaria,
  );

  Entrega? entregaPorId(String id) {
    for (final entrega in entregas) {
      if (entrega.id == id) return entrega;
    }
    return null;
  }

  /// A unidade vem do cadastro do morador; sem ela, nada é registrado.
  Entrega? registrarEntrega({
    required TipoEntrega tipo,
    String estabelecimento = '',
    String codigo = '',
    String observacao = '',
  }) {
    final unidade = usuario.unidadeAtual;
    if (unidade == null) return null;
    final entrega = Entrega(
      id: novoId('entrega'),
      tipo: tipo,
      unidade: unidade,
      criadaEm: agora,
      estabelecimento: estabelecimento,
      observacao: observacao,
      codigo: codigo.isEmpty ? null : CodigoDoAplicativo(codigo),
      historico: [
        EventoEntrega(
          data: agora,
          descricao: 'Entrega registrada neste aparelho',
        ),
      ],
    );
    entregas.add(entrega);
    notifyListeners();
    return entrega;
  }

  bool podeCancelarEntrega(Entrega entrega) => TransicoesDeEntrega.permitida(
    perfilAtivo,
    entrega.status,
    StatusEntrega.cancelada,
  );

  bool podeConfirmarEntrega(Entrega entrega) =>
      Permissoes.confirmarEntregas(perfilAtivo) &&
      TransicoesDeEntrega.permitida(
        perfilAtivo,
        entrega.status,
        StatusEntrega.recebida,
      );

  /// Ação explícita da portaria; revelar o código não passa por aqui. O
  /// código já cumpriu sua função e é descartado.
  bool confirmarRecebimento(Entrega entrega) {
    if (!podeConfirmarEntrega(entrega)) return false;
    entrega
      ..status = StatusEntrega.recebida
      ..removerCodigo()
      ..historico.add(
        EventoEntrega(
          data: agora,
          descricao: 'Recebimento confirmado no perfil Portaria (demonstração)',
        ),
      );
    notifyListeners();
    return true;
  }

  /// O código deixa de ser necessário e é descartado junto com o registro.
  bool cancelarEntrega(Entrega entrega) {
    if (!podeCancelarEntrega(entrega)) return false;
    entrega
      ..status = StatusEntrega.cancelada
      ..removerCodigo()
      ..historico.add(
        EventoEntrega(data: agora, descricao: 'Entrega cancelada pelo morador'),
      );
    notifyListeners();
    return true;
  }

  void removerCodigoDaEntrega(Entrega entrega) {
    if (!entrega.temCodigo) return;
    entrega
      ..removerCodigo()
      ..historico.add(
        EventoEntrega(data: agora, descricao: 'Código removido pelo morador'),
      );
    notifyListeners();
  }

  /// O alerta nunca leva o código, porque notificações ficam expostas.
  Alerta alertaDaEntrega(Entrega entrega) {
    final titulo = switch (entrega.status) {
      StatusEntrega.aguardando => 'Entrega cadastrada',
      StatusEntrega.recebida => 'Entrega recebida pela portaria',
      StatusEntrega.cancelada => 'Entrega cancelada',
    };
    return Alerta(
      chave: 'entrega:${entrega.id}:${entrega.status.name}',
      tipo: TipoAlerta.entrega,
      titulo: titulo,
      detalhe: entrega.titulo,
      itemId: entrega.id,
      dispensavel: true,
    );
  }
}
