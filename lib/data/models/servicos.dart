import 'package:siscon_mobile/core/utils/formatadores.dart';

enum StatusEncomenda {
  pendente('Pendente'),
  retirada('Retirada');

  const StatusEncomenda(this.rotulo);

  final String rotulo;
}

class Encomenda {
  Encomenda({
    required this.id,
    required this.titulo,
    required this.local,
    required this.recebidaEm,
    required this.status,
    this.retiradaEm,
  });

  final String id;
  final String titulo;
  final String local;
  final DateTime recebidaEm;
  StatusEncomenda status;
  DateTime? retiradaEm;
}

enum StatusVisitante {
  autorizado('Autorizado'),
  cancelado('Cancelado');

  const StatusVisitante(this.rotulo);

  final String rotulo;
}

class Visitante {
  Visitante({
    required this.id,
    required this.nome,
    required this.dataDaVisita,
    this.documento = '',
    this.observacao = '',
    this.status = StatusVisitante.autorizado,
  });

  final String id;
  final String nome;
  final DateTime dataDaVisita;
  final String documento;
  final String observacao;
  StatusVisitante status;

  bool expirado(DateTime agora) =>
      status == StatusVisitante.autorizado &&
      diasEntre(agora, dataDaVisita) < 0;

  /// Só autorizações ainda válidas podem ser canceladas.
  bool podeCancelar(DateTime agora) =>
      status == StatusVisitante.autorizado && !expirado(agora);

  String situacao(DateTime agora) =>
      expirado(agora) ? 'Expirado' : status.rotulo;
}

enum StatusSolicitacao {
  aberta('Aberta'),
  emAtendimento('Em atendimento');

  const StatusSolicitacao(this.rotulo);

  final String rotulo;
}

/// Registro de um momento da solicitação.
class EventoSolicitacao {
  const EventoSolicitacao({required this.data, required this.descricao});

  final DateTime data;
  final String descricao;
}

class Solicitacao {
  Solicitacao({
    required this.id,
    required this.titulo,
    required this.local,
    required this.descricao,
    required this.categoria,
    required this.criadaEm,
    required this.historico,
    this.status = StatusSolicitacao.aberta,
  });

  static const categorias = [
    'Elétrica',
    'Hidráulica',
    'Limpeza',
    'Estrutura',
    'Outros',
  ];

  final String id;
  final String titulo;
  final String local;
  final String descricao;
  final String categoria;
  final DateTime criadaEm;
  final List<EventoSolicitacao> historico;
  final StatusSolicitacao status;
}

class Mensagem {
  const Mensagem({required this.texto, this.daAdministracao = false});

  final String texto;
  final bool daAdministracao;
}
