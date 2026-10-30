enum StatusEncomenda {
  pendente('Pendente'),
  retirada('Retirada');

  const StatusEncomenda(this.rotulo);

  final String rotulo;
}

class Encomenda {
  Encomenda({
    required this.titulo,
    required this.detalhe,
    required this.status,
  });

  final String titulo;
  final String detalhe;
  StatusEncomenda status;
}

enum StatusVisitante {
  autorizado('Autorizado'),
  revogado('Revogado');

  const StatusVisitante(this.rotulo);

  final String rotulo;
}

class Visitante {
  Visitante({
    required this.nome,
    required this.dataDaVisita,
    this.documento = '',
    this.status = StatusVisitante.autorizado,
  });

  final String nome;
  final DateTime dataDaVisita;
  final String documento;
  StatusVisitante status;
}

enum StatusSolicitacao {
  aberta('Aberta'),
  emAtendimento('Em atendimento');

  const StatusSolicitacao(this.rotulo);

  final String rotulo;
}

class Solicitacao {
  Solicitacao({
    required this.titulo,
    required this.descricao,
    required this.categoria,
    this.status = StatusSolicitacao.aberta,
  });

  static const categorias = [
    'Elétrica',
    'Hidráulica',
    'Limpeza',
    'Estrutura',
    'Outros',
  ];

  final String titulo;
  final String descricao;
  final String categoria;
  final StatusSolicitacao status;
}

class Mensagem {
  const Mensagem({required this.texto, this.daAdministracao = false});

  final String texto;
  final bool daAdministracao;
}
