import 'package:flutter/material.dart';

/// Modelos simples usados apenas pela interface.
/// Quando houver API, estes modelos serão preenchidos com dados reais.

class Usuario {
  const Usuario({
    required this.nome,
    required this.iniciais,
    required this.condominio,
    required this.unidade,
  });

  final String nome;
  final String iniciais;
  final String condominio;
  final String unidade;
}

class ItemCobranca {
  const ItemCobranca({required this.descricao, required this.valor});

  final String descricao;
  final String valor;
}

class Cobranca {
  const Cobranca({
    required this.titulo,
    required this.valor,
    required this.vencimentoCurto,
    required this.vencimentoLongo,
    required this.diasParaVencer,
    required this.cicloDias,
    required this.itens,
  });

  final String titulo;
  final String valor;
  final String vencimentoCurto;
  final String vencimentoLongo;

  /// Dias que faltam para o vencimento e tamanho do ciclo (para a barra).
  final int diasParaVencer;
  final int cicloDias;
  final List<ItemCobranca> itens;
}

class Pagamento {
  const Pagamento({
    required this.titulo,
    required this.pagoEm,
    required this.valor,
  });

  final String titulo;
  final String pagoEm;
  final String valor;
}

class Comunicado {
  const Comunicado({
    required this.origem,
    required this.quando,
    required this.titulo,
    required this.resumo,
    required this.cor,
    required this.corSoft,
    this.novo = false,
  });

  final String origem;
  final String quando;
  final String titulo;
  final String resumo;
  final Color cor;
  final Color corSoft;
  final bool novo;
}

class Aviso {
  const Aviso({
    required this.categoria,
    required this.titulo,
    required this.mes,
    required this.dia,
    required this.diaSemana,
    required this.horario,
    required this.descricao,
    required this.local,
    required this.localIcon,
    required this.cor,
    required this.corSoft,
    this.novo = false,
    this.destaque = false,
  });

  final String categoria;
  final String titulo;
  final String mes;
  final String dia;
  final String diaSemana;
  final String horario;
  final String descricao;
  final String local;
  final IconData localIcon;
  final Color cor;
  final Color corSoft;
  final bool novo;
  final bool destaque;
}

class Reserva {
  const Reserva({
    required this.mes,
    required this.dia,
    required this.local,
    required this.quando,
    required this.status,
  });

  final String mes;
  final String dia;
  final String local;
  final String quando;
  final String status;
}

class Solicitacao {
  const Solicitacao({required this.titulo, required this.detalhe});

  final String titulo;
  final String detalhe;
}
