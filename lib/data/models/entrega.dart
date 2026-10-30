import 'package:siscon_mobile/data/models/perfil_de_acesso.dart';
import 'package:siscon_mobile/data/models/usuario.dart';

enum TipoEntrega {
  comida('Comida'),
  mercado('Mercado'),
  farmacia('Farmácia'),
  outros('Outros');

  const TipoEntrega(this.rotulo);

  final String rotulo;
}

enum ModalidadeDeRecebimento {
  somentePortaria('Entregas somente na portaria'),
  portaComAutorizacao('Entregas na porta do apartamento, mediante autorização'),
  ambas('Entregas na portaria ou na porta, mediante autorização');

  const ModalidadeDeRecebimento(this.descricao);

  final String descricao;
}

/// Regras gerais do condomínio; o morador apenas as consulta.
class RegrasDeRecebimento {
  const RegrasDeRecebimento({required this.modalidade});

  final ModalidadeDeRecebimento modalidade;
}

/// Código fornecido pelo aplicativo de delivery. É sensível porque pode
/// confirmar o recebimento do pedido, então o valor só sai por
/// [Entrega.codigoPara] e nunca aparece em textos de log.
class CodigoDoAplicativo {
  const CodigoDoAplicativo(this._valor);

  final String _valor;

  @override
  String toString() => 'CodigoDoAplicativo(oculto)';
}

enum StatusEntrega {
  aguardando('Aguardando'),
  recebida('Recebida'),
  cancelada('Cancelada');

  const StatusEntrega(this.rotulo);

  final String rotulo;
}

/// Quem pode levar a entrega de um status a outro. Confirmar o recebimento é
/// da portaria e só existirá com backend e autenticação.
abstract final class TransicoesDeEntrega {
  static const _permitidas = {
    PerfilDeAcesso.morador: {
      StatusEntrega.aguardando: {StatusEntrega.cancelada},
    },
    PerfilDeAcesso.portaria: {
      StatusEntrega.aguardando: {StatusEntrega.recebida},
    },
  };

  static bool permitida(
    PerfilDeAcesso perfil,
    StatusEntrega de,
    StatusEntrega para,
  ) => _permitidas[perfil]?[de]?.contains(para) ?? false;
}

class EventoEntrega {
  const EventoEntrega({required this.data, required this.descricao});

  final DateTime data;
  final String descricao;
}

class Entrega {
  Entrega({
    required this.id,
    required this.tipo,
    required this.unidade,
    required this.criadaEm,
    this.estabelecimento = '',
    this.observacao = '',
    this.status = StatusEntrega.aguardando,
    this._codigo,
    List<EventoEntrega>? historico,
  }) : historico = historico ?? [];

  static const _podemConsultarCodigo = {
    PerfilDeAcesso.morador,
    PerfilDeAcesso.portaria,
  };

  final String id;
  final TipoEntrega tipo;

  /// Preenchido a partir do cadastro do morador.
  final Unidade unidade;
  final DateTime criadaEm;

  /// Nome do aplicativo ou da loja, se o morador informar.
  final String estabelecimento;
  final String observacao;
  StatusEntrega status;
  CodigoDoAplicativo? _codigo;
  final List<EventoEntrega> historico;

  String get titulo => estabelecimento.isEmpty
      ? tipo.rotulo
      : '${tipo.rotulo} · $estabelecimento';

  bool get temCodigo => _codigo != null;

  /// Revela o código a quem pode consultá-lo. Consultar não muda o status.
  String? codigoPara(PerfilDeAcesso perfil) =>
      _podemConsultarCodigo.contains(perfil) ? _codigo?._valor : null;

  void removerCodigo() => _codigo = null;
}
