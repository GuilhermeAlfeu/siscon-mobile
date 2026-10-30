import 'package:flutter/foundation.dart';

import 'package:siscon_mobile/data/estado/gerador_de_codigo.dart';
import 'package:siscon_mobile/data/models/models.dart';

/// Regras da Entrega Segura, separadas do restante do `AppStore`.
///
/// Toda mudança de status passa por [TransicoesDeEntrega]. Os métodos
/// `simular...` representam a portaria apenas na demonstração.
mixin EstadoDeEntregas on ChangeNotifier {
  DateTime get agora;
  String novoId(String prefixo);

  List<Entrega> entregas = [];
  RegrasDeRecebimento regrasDeRecebimento = const RegrasDeRecebimento(
    modalidade: ModalidadeDeRecebimento.somentePortaria,
  );
  GeradorDeCodigo geradorDeCodigo = GeradorDeCodigo();

  Entrega? entregaPorId(String id) {
    for (final entrega in entregas) {
      if (entrega.id == id) return entrega;
    }
    return null;
  }

  /// Todo código já emitido fica de fora: nenhum é reutilizado.
  Set<String> get _codigosEmitidos => {
    for (final entrega in entregas) ...[
      entrega.codigo.valor,
      ...entrega.codigosAnteriores.map((c) => c.valor),
    ],
  };

  CodigoEntrega _novoCodigo() {
    final geradoEm = agora;
    return CodigoEntrega(
      valor: geradorDeCodigo.gerar(_codigosEmitidos),
      geradoEm: geradoEm,
      expiraEm: geradoEm.add(regrasDeRecebimento.validadeDoCodigo),
    );
  }

  /// Devolve a entrega criada, ou null se o local contrariar as regras.
  Entrega? cadastrarEntrega({
    required TipoEntrega tipo,
    required LocalDeRecebimento local,
    String estabelecimento = '',
    DateTime? previsao,
    String observacoes = '',
  }) {
    if (!regrasDeRecebimento.permite(local)) return null;
    final entrega = Entrega(
      id: novoId('entrega'),
      tipo: tipo,
      local: local,
      criadaEm: agora,
      codigo: _novoCodigo(),
      estabelecimento: estabelecimento,
      previsao: previsao,
      observacoes: observacoes,
      historico: [
        EventoEntrega(
          data: agora,
          descricao: 'Entrega cadastrada neste aparelho',
        ),
      ],
    );
    entregas.add(entrega);
    notifyListeners();
    return entrega;
  }

  bool podeCancelarEntrega(Entrega entrega) => TransicoesDeEntrega.permitida(
    PerfilDeAcesso.morador,
    entrega.statusEm(agora),
    StatusEntrega.cancelada,
  );

  bool cancelarEntrega(Entrega entrega) {
    if (!podeCancelarEntrega(entrega)) return false;
    entrega
      ..status = StatusEntrega.cancelada
      ..codigo.estado = EstadoDoCodigo.cancelado;
    entrega.historico.add(
      EventoEntrega(data: agora, descricao: 'Entrega cancelada pelo morador'),
    );
    notifyListeners();
    return true;
  }

  /// Só depois da expiração: invalida o código anterior e emite outro.
  bool renovarCodigo(Entrega entrega) {
    final permitido = TransicoesDeEntrega.permitida(
      PerfilDeAcesso.morador,
      entrega.statusEm(agora),
      StatusEntrega.aguardando,
    );
    if (!permitido) return false;
    final anterior = entrega.codigo;
    entrega.historico
      ..add(
        EventoEntrega(data: anterior.expiraEm, descricao: 'Código expirado'),
      )
      ..add(EventoEntrega(data: agora, descricao: 'Novo código gerado'));
    final novo = _novoCodigo();
    anterior.estado = EstadoDoCodigo.substituido;
    entrega
      ..codigosAnteriores.add(anterior)
      ..codigo = novo
      ..status = StatusEntrega.aguardando;
    notifyListeners();
    return true;
  }

  /// Alerta da situação atual; a chave muda a cada novo acontecimento.
  Alerta alertaDaEntrega(Entrega entrega) {
    final status = entrega.statusEm(agora);
    final (titulo, demonstrativo) = switch (status) {
      StatusEntrega.aguardando => ('Entrega cadastrada', false),
      StatusEntrega.entregadorChegou => ('Entregador chegou', true),
      StatusEntrega.recebidaNaPortaria => ('Pedido recebido na portaria', true),
      StatusEntrega.entregueAoMorador => ('Pedido entregue ao morador', true),
      StatusEntrega.cancelada => ('Entrega cancelada', false),
      StatusEntrega.expirada => ('Entrega expirada', false),
    };
    return Alerta(
      chave: 'entrega:${entrega.id}:${status.name}:${entrega.codigo.valor}',
      tipo: TipoAlerta.entrega,
      titulo: demonstrativo ? '$titulo (demonstração)' : titulo,
      detalhe: entrega.titulo,
      itemId: entrega.id,
      dispensavel: true,
      demonstrativo: demonstrativo,
    );
  }

  /// Próximos passos que a simulação da portaria pode demonstrar.
  Set<StatusEntrega> passosSimulaveis(Entrega entrega) =>
      TransicoesDeEntrega.para(
        PerfilDeAcesso.portaria,
        entrega.statusEm(agora),
      );

  /// Demonstração: nada aqui veio de uma portaria real.
  bool simularStatusDaPortaria(Entrega entrega, StatusEntrega para) {
    if (!passosSimulaveis(entrega).contains(para)) return false;
    entrega.status = para;
    if (para != StatusEntrega.entregadorChegou) {
      entrega.codigo.estado = EstadoDoCodigo.usado;
    }
    entrega.historico.add(
      EventoEntrega(
        data: agora,
        descricao: '${para.rotulo} (simulação)',
        demonstrativo: true,
      ),
    );
    notifyListeners();
    return true;
  }
}
