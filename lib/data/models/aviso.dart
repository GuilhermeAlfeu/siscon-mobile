import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/models/json.dart';

enum CategoriaAviso {
  manutencao('MANUTENÇÃO'),
  reuniao('REUNIÃO'),
  areasComuns('ÁREAS COMUNS'),
  portaria('PORTARIA');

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
    this.criadoNoApp = false,
  });

  factory Aviso.deJson(Json json) => Aviso(
    id: json['id'] as String,
    categoria: CategoriaAviso.values.byName(json['categoria'] as String),
    titulo: json['titulo'] as String,
    data: DateTime.parse(json['data'] as String),
    horario: json['horario'] as String,
    descricao: json['descricao'] as String,
    local: json['local'] as String,
    publicadoEm: DateTime.parse(json['publicadoEm'] as String),
    origem: json['origem'] as String,
    resumo: json['resumo'] as String?,
    novo: json['novo'] as bool,
    criadoNoApp: true,
  );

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

  /// Publicado pela portaria ou pelo síndico no app; pode ser excluído.
  final bool criadoNoApp;

  bool encerrado(DateTime agora) => diasEntre(agora, data) < 0;

  /// Situação inicial; a leitura feita pelo morador fica no `AppStore`.
  bool naoLido(DateTime agora) => novo && !encerrado(agora);

  Json paraJson() => {
    'id': id,
    'categoria': categoria.name,
    'titulo': titulo,
    'data': data.toIso8601String(),
    'horario': horario,
    'descricao': descricao,
    'local': local,
    'publicadoEm': publicadoEm.toIso8601String(),
    'origem': origem,
    'resumo': resumo,
    'novo': novo,
  };
}
