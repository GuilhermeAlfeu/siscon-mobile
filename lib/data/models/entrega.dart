import 'package:siscon_mobile/data/models/json.dart';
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

  factory EventoEntrega.deJson(Json json) => EventoEntrega(
    data: DateTime.parse(json['data'] as String),
    descricao: json['descricao'] as String,
  );

  final DateTime data;
  final String descricao;

  Json paraJson() => {'data': data.toIso8601String(), 'descricao': descricao};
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

  factory Entrega.deJson(Json json) {
    final codigo = json['codigo'] as String?;
    return Entrega(
      id: json['id'] as String,
      tipo: TipoEntrega.values.byName(json['tipo'] as String),
      unidade: Unidade(
        condominio: json['condominio'] as String,
        bloco: json['bloco'] as String,
        apartamento: json['apartamento'] as String,
      ),
      criadaEm: DateTime.parse(json['criadaEm'] as String),
      estabelecimento: json['estabelecimento'] as String,
      observacao: json['observacao'] as String,
      status: StatusEntrega.values.byName(json['status'] as String),
      codigo: codigo == null ? null : CodigoDoAplicativo(codigo),
      historico: listaDeJson(json['historico'], EventoEntrega.deJson),
    );
  }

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

  /// Usado só no estado salvo na área privada do app.
  Json paraJson() => {
    'id': id,
    'tipo': tipo.name,
    'condominio': unidade.condominio,
    'bloco': unidade.bloco,
    'apartamento': unidade.apartamento,
    'criadaEm': criadaEm.toIso8601String(),
    'estabelecimento': estabelecimento,
    'observacao': observacao,
    'status': status.name,
    'codigo': _codigo?._valor,
    'historico': historico.map((e) => e.paraJson()).toList(),
  };
}
