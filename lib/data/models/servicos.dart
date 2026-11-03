import 'dart:typed_data';

import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/models/json.dart';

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

  factory Encomenda.deJson(Json json) => Encomenda(
    id: json['id'] as String,
    titulo: json['titulo'] as String,
    local: json['local'] as String,
    recebidaEm: DateTime.parse(json['recebidaEm'] as String),
    status: StatusEncomenda.values.byName(json['status'] as String),
    retiradaEm: dataOpcional(json['retiradaEm']),
  );

  final String id;
  final String titulo;
  final String local;
  final DateTime recebidaEm;
  StatusEncomenda status;
  DateTime? retiradaEm;

  Json paraJson() => {
    'id': id,
    'titulo': titulo,
    'local': local,
    'recebidaEm': recebidaEm.toIso8601String(),
    'status': status.name,
    'retiradaEm': retiradaEm?.toIso8601String(),
  };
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

  factory Visitante.deJson(Json json) => Visitante(
    id: json['id'] as String,
    nome: json['nome'] as String,
    dataDaVisita: DateTime.parse(json['dataDaVisita'] as String),
    documento: json['documento'] as String,
    observacao: json['observacao'] as String,
    status: StatusVisitante.values.byName(json['status'] as String),
  );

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

  Json paraJson() => {
    'id': id,
    'nome': nome,
    'dataDaVisita': dataDaVisita.toIso8601String(),
    'documento': documento,
    'observacao': observacao,
    'status': status.name,
  };
}

enum StatusSolicitacao {
  aberta('Aberta'),
  emAtendimento('Em atendimento'),
  concluida('Concluída');

  const StatusSolicitacao(this.rotulo);

  final String rotulo;
}

/// Registro de um momento da solicitação.
class EventoSolicitacao {
  const EventoSolicitacao({required this.data, required this.descricao});

  factory EventoSolicitacao.deJson(Json json) => EventoSolicitacao(
    data: DateTime.parse(json['data'] as String),
    descricao: json['descricao'] as String,
  );

  final DateTime data;
  final String descricao;

  Json paraJson() => {'data': data.toIso8601String(), 'descricao': descricao};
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
    this.foto,
    this.status = StatusSolicitacao.aberta,
  });

  factory Solicitacao.deJson(Json json) => Solicitacao(
    id: json['id'] as String,
    titulo: json['titulo'] as String,
    local: json['local'] as String,
    descricao: json['descricao'] as String,
    categoria: json['categoria'] as String,
    criadaEm: DateTime.parse(json['criadaEm'] as String),
    historico: listaDeJson(json['historico'], EventoSolicitacao.deJson),
    foto: fotoDeJson(json['foto']),
    status: StatusSolicitacao.values.byName(json['status'] as String),
  );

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
  final Uint8List? foto;
  StatusSolicitacao status;

  Json paraJson() => {
    'id': id,
    'titulo': titulo,
    'local': local,
    'descricao': descricao,
    'categoria': categoria,
    'criadaEm': criadaEm.toIso8601String(),
    'historico': historico.map((e) => e.paraJson()).toList(),
    'foto': fotoParaJson(foto),
    'status': status.name,
  };
}

class Mensagem {
  const Mensagem({required this.texto, this.daAdministracao = false});

  factory Mensagem.deJson(Json json) => Mensagem(
    texto: json['texto'] as String,
    daAdministracao: json['daAdministracao'] as bool,
  );

  final String texto;
  final bool daAdministracao;

  Json paraJson() => {'texto': texto, 'daAdministracao': daAdministracao};
}
