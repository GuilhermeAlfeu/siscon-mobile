import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/utils/formatadores.dart';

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
    required this.vencimento,
    required this.cicloDias,
    required this.itens,
  });

  final String titulo;
  final String valor;
  final DateTime vencimento;

  /// Tamanho do ciclo de cobrança (para a barra).
  final int cicloDias;
  final List<ItemCobranca> itens;

  /// Negativo depois do vencimento.
  int diasParaVencer(DateTime agora) => diasEntre(agora, vencimento);
  bool vencida(DateTime agora) => diasParaVencer(agora) < 0;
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
    required this.publicadoEm,
    required this.dataDoEvento,
    required this.titulo,
    required this.resumo,
    required this.cor,
    required this.corSoft,
    this.novo = false,
  });

  final String origem;
  final DateTime publicadoEm;
  final DateTime dataDoEvento;
  final String titulo;
  final String resumo;
  final Color cor;
  final Color corSoft;
  final bool novo;

  bool encerrado(DateTime agora) => diasEntre(agora, dataDoEvento) < 0;
  bool naoLido(DateTime agora) => novo && !encerrado(agora);
}

class Aviso {
  const Aviso({
    required this.categoria,
    required this.titulo,
    required this.data,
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
  final DateTime data;
  final String horario;
  final String descricao;
  final String local;
  final IconData localIcon;
  final Color cor;
  final Color corSoft;
  final bool novo;
  final bool destaque;

  bool encerrado(DateTime agora) => diasEntre(agora, data) < 0;
  bool naoLido(DateTime agora) => novo && !encerrado(agora);
}
