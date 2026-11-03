import 'dart:typed_data';

import 'package:siscon_mobile/data/models/json.dart';

class Contato {
  const Contato({
    required this.id,
    required this.nome,
    required this.telefone,
    this.descricao = '',
  });

  factory Contato.deJson(Json json) => Contato(
    id: json['id'] as String,
    nome: json['nome'] as String,
    telefone: json['telefone'] as String,
    descricao: json['descricao'] as String,
  );

  final String id;
  final String nome;
  final String telefone;
  final String descricao;

  Json paraJson() => {
    'id': id,
    'nome': nome,
    'telefone': telefone,
    'descricao': descricao,
  };
}

enum StatusAchado {
  disponivel('Disponível'),
  devolvido('Devolvido');

  const StatusAchado(this.rotulo);

  final String rotulo;
}

class Achado {
  Achado({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.registradoEm,
    this.foto,
    this.status = StatusAchado.disponivel,
  });

  factory Achado.deJson(Json json) => Achado(
    id: json['id'] as String,
    nome: json['nome'] as String,
    descricao: json['descricao'] as String,
    registradoEm: DateTime.parse(json['registradoEm'] as String),
    foto: fotoDeJson(json['foto']),
    status: StatusAchado.values.byName(json['status'] as String),
  );

  final String id;
  final String nome;
  final String descricao;
  final DateTime registradoEm;
  final Uint8List? foto;
  StatusAchado status;

  Json paraJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'registradoEm': registradoEm.toIso8601String(),
    'foto': fotoParaJson(foto),
    'status': status.name,
  };
}

enum TipoLancamento {
  receita('Receita'),
  despesa('Despesa');

  const TipoLancamento(this.rotulo);

  final String rotulo;
}

/// Movimento da prestação de contas do condomínio.
class Lancamento {
  const Lancamento({
    required this.id,
    required this.descricao,
    required this.tipo,
    required this.valorCentavos,
    required this.mes,
  });

  factory Lancamento.deJson(Json json) => Lancamento(
    id: json['id'] as String,
    descricao: json['descricao'] as String,
    tipo: TipoLancamento.values.byName(json['tipo'] as String),
    valorCentavos: json['valorCentavos'] as int,
    mes: DateTime.parse(json['mes'] as String),
  );

  final String id;
  final String descricao;
  final TipoLancamento tipo;
  final int valorCentavos;

  /// Primeiro dia do mês de competência.
  final DateTime mes;

  Json paraJson() => {
    'id': id,
    'descricao': descricao,
    'tipo': tipo.name,
    'valorCentavos': valorCentavos,
    'mes': mes.toIso8601String(),
  };
}
