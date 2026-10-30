import 'package:siscon_mobile/data/models/perfil_de_acesso.dart';

enum TipoEntrega {
  comida('Comida'),
  mercado('Mercado'),
  farmacia('Farmácia'),
  outros('Outros');

  const TipoEntrega(this.rotulo);

  final String rotulo;
}

enum LocalDeRecebimento {
  portaria('Na portaria'),
  porta('Na porta do apartamento, mediante autorização');

  const LocalDeRecebimento(this.rotulo);

  final String rotulo;
}

enum ModalidadeDeRecebimento {
  somentePortaria('Entregas somente na portaria', {
    LocalDeRecebimento.portaria,
  }),
  portaComAutorizacao(
    'Entregas na porta do apartamento, mediante autorização',
    {LocalDeRecebimento.porta},
  ),
  ambas('Entregas na portaria ou na porta, mediante autorização', {
    LocalDeRecebimento.portaria,
    LocalDeRecebimento.porta,
  });

  const ModalidadeDeRecebimento(this.descricao, this.locais);

  final String descricao;
  final Set<LocalDeRecebimento> locais;
}

/// Regras gerais do condomínio; o morador apenas as consulta.
class RegrasDeRecebimento {
  const RegrasDeRecebimento({
    required this.modalidade,
    this.validadeDoCodigo = const Duration(minutes: 60),
  });

  final ModalidadeDeRecebimento modalidade;
  final Duration validadeDoCodigo;

  bool permite(LocalDeRecebimento local) => modalidade.locais.contains(local);
}

enum EstadoDoCodigo { ativo, usado, cancelado, substituido }

/// Código demonstrativo: identifica a entrega, sem controlar acesso.
class CodigoEntrega {
  CodigoEntrega({
    required this.valor,
    required this.geradoEm,
    required this.expiraEm,
  });

  final String valor;
  final DateTime geradoEm;
  final DateTime expiraEm;
  EstadoDoCodigo estado = EstadoDoCodigo.ativo;

  bool expirado(DateTime agora) =>
      estado == EstadoDoCodigo.ativo && !agora.isBefore(expiraEm);

  bool valido(DateTime agora) =>
      estado == EstadoDoCodigo.ativo && !expirado(agora);
}

enum StatusEntrega {
  aguardando('Aguardando entrega'),
  entregadorChegou('Entregador chegou'),
  recebidaNaPortaria('Recebida na portaria'),
  entregueAoMorador('Entregue ao morador'),
  cancelada('Cancelada'),
  expirada('Expirada');

  const StatusEntrega(this.rotulo);

  final String rotulo;
}

/// Quem pode levar a entrega de um status a outro. A expiração não aparece
/// aqui porque decorre do tempo, não de uma ação.
abstract final class TransicoesDeEntrega {
  static const _permitidas = {
    PerfilDeAcesso.morador: {
      StatusEntrega.aguardando: {StatusEntrega.cancelada},
      StatusEntrega.expirada: {
        StatusEntrega.aguardando,
        StatusEntrega.cancelada,
      },
    },
    PerfilDeAcesso.portaria: {
      StatusEntrega.aguardando: {
        StatusEntrega.entregadorChegou,
        StatusEntrega.recebidaNaPortaria,
      },
      StatusEntrega.entregadorChegou: {
        StatusEntrega.recebidaNaPortaria,
        StatusEntrega.entregueAoMorador,
      },
      StatusEntrega.recebidaNaPortaria: {StatusEntrega.entregueAoMorador},
    },
  };

  static Set<StatusEntrega> para(PerfilDeAcesso perfil, StatusEntrega status) =>
      _permitidas[perfil]?[status] ?? const {};

  static bool permitida(
    PerfilDeAcesso perfil,
    StatusEntrega de,
    StatusEntrega para,
  ) => TransicoesDeEntrega.para(perfil, de).contains(para);
}

class EventoEntrega {
  const EventoEntrega({
    required this.data,
    required this.descricao,
    this.demonstrativo = false,
  });

  final DateTime data;
  final String descricao;

  /// Evento produzido pela simulação, nunca por uma portaria real.
  final bool demonstrativo;
}

class Entrega {
  Entrega({
    required this.id,
    required this.tipo,
    required this.local,
    required this.criadaEm,
    required this.codigo,
    this.estabelecimento = '',
    this.previsao,
    this.observacoes = '',
    this.status = StatusEntrega.aguardando,
    List<EventoEntrega>? historico,
  }) : historico = historico ?? [];

  final String id;
  final TipoEntrega tipo;
  final LocalDeRecebimento local;
  final DateTime criadaEm;
  final String estabelecimento;
  final DateTime? previsao;
  final String observacoes;

  /// Código vigente; os anteriores ficam em [codigosAnteriores].
  CodigoEntrega codigo;
  final codigosAnteriores = <CodigoEntrega>[];
  StatusEntrega status;
  final List<EventoEntrega> historico;

  String get titulo => estabelecimento.isEmpty
      ? tipo.rotulo
      : '${tipo.rotulo} · $estabelecimento';

  bool get _ativa =>
      status == StatusEntrega.aguardando ||
      status == StatusEntrega.entregadorChegou;

  /// Status considerando o tempo: o código vencido expira a entrega.
  StatusEntrega statusEm(DateTime agora) =>
      _ativa && codigo.expirado(agora) ? StatusEntrega.expirada : status;

  bool aguardada(DateTime agora) {
    final atual = statusEm(agora);
    return atual == StatusEntrega.aguardando ||
        atual == StatusEntrega.entregadorChegou ||
        atual == StatusEntrega.recebidaNaPortaria;
  }

  /// Histórico com a expiração, que acontece sem nenhuma ação registrada.
  List<EventoEntrega> historicoEm(DateTime agora) => [
    ...historico,
    if (statusEm(agora) == StatusEntrega.expirada)
      EventoEntrega(data: codigo.expiraEm, descricao: 'Código expirado'),
  ];
}
