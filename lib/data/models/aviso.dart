import 'package:siscon_mobile/core/utils/formatadores.dart';

enum CategoriaAviso {
  manutencao('MANUTENÇÃO'),
  reuniao('REUNIÃO'),
  areasComuns('ÁREAS COMUNS');

  const CategoriaAviso(this.rotulo);

  final String rotulo;
}

class Aviso {
  const Aviso({
    required this.id,
    required this.categoria,
    required this.titulo,
    required this.data,
    required this.horario,
    required this.descricao,
    required this.local,
    required this.publicadoEm,
    this.origem = 'ADMINISTRAÇÃO',
    this.resumo,
    this.novo = false,
    this.destaque = false,
  });

  final String id;
  final CategoriaAviso categoria;
  final String titulo;
  final DateTime data;
  final String horario;
  final String descricao;
  final String local;
  final DateTime publicadoEm;
  final String origem;

  /// Texto curto da seção "No seu condomínio"; sem ele, o aviso só aparece
  /// na aba Avisos.
  final String? resumo;
  final bool novo;
  final bool destaque;

  bool encerrado(DateTime agora) => diasEntre(agora, data) < 0;

  /// Situação inicial; a leitura feita pelo morador fica no `AppStore`.
  bool naoLido(DateTime agora) => novo && !encerrado(agora);
}
