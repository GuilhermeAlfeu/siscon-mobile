import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/estado/estado_da_comunidade.dart';
import 'package:siscon_mobile/data/estado/estado_de_entregas.dart';
import 'package:siscon_mobile/data/models/json.dart';
import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/data/repositories/siscon_repository.dart';

export 'package:siscon_mobile/data/models/models.dart';

/// Estado demonstrativo em memória: não substitui uma API ou banco de dados.
class AppStore extends ChangeNotifier
    with EstadoDeEntregas, EstadoDaComunidade {
  static final AppStore instance = AppStore._();
  AppStore._();

  /// Perfil da demonstração; com login, virá da conta da pessoa.
  @override
  PerfilDeAcesso perfilAtivo = PerfilDeAcesso.morador;
  bool modoEscuro = false;

  /// Só depois de restaurar o estado as mudanças passam a ser gravadas.
  bool persistenciaAtiva = false;
  var _salvamentoAgendado = false;
  Future<void> _ultimoSalvamento = Future.value();

  /// Fonte da hora atual; os testes substituem para fixar o momento.
  DateTime Function() relogio = DateTime.now;
  @override
  DateTime get agora => relogio();

  @override
  Usuario usuario = const Usuario(nome: '', iniciais: '', unidades: []);

  /// Foto de perfil: fonte única para o cabeçalho e para Meu Perfil.
  Uint8List? fotoPerfil;
  String telefone = '';
  String email = '';
  List<Aviso> avisos = [];
  List<Cobranca> cobrancasEmAberto = [];
  List<Pagamento> pagamentos = [];
  List<Espaco> espacos = [];
  List<Reserva> reservas = [];
  List<Encomenda> encomendas = [];
  List<Visitante> visitantes = [];
  List<Solicitacao> solicitacoes = [];
  List<Mensagem> mensagens = [];
  Map<String, bool> preferencias = {};

  /// Leitura feita pelo morador, por id do aviso; true = não lido.
  final _leituras = <String, bool>{};

  /// Chaves dos alertas dispensáveis que o morador já viu.
  final _alertasVistos = <String>{};
  var _ultimoId = 0;
  static const _diasDeAlertaDeVencimento = 7;

  /// Preenche o estado a partir do repositório, descartando o que havia.
  Future<void> carregar(SisconRepository repositorio) async {
    usuario = await repositorio.buscarUsuario();
    telefone = '';
    email = '';
    avisos = [...await repositorio.buscarAvisos()];
    cobrancasEmAberto = [...await repositorio.buscarCobrancasEmAberto()];
    pagamentos = [...await repositorio.buscarPagamentos()];
    espacos = [...await repositorio.buscarEspacos()];
    reservas = [...await repositorio.buscarReservas()];
    encomendas = [...await repositorio.buscarEncomendas()];
    entregas = [...await repositorio.buscarEntregas()];
    regrasDeRecebimento = await repositorio.buscarRegrasDeRecebimento();
    fotoPerfil = await Servicos.fotoPerfil.carregar();
    visitantes = [...await repositorio.buscarVisitantes()];
    solicitacoes = [...await repositorio.buscarSolicitacoes()];
    mensagens = [...await repositorio.buscarMensagens()];
    preferencias = {...await repositorio.buscarPreferencias()};
    contatos = [...await repositorio.buscarContatos()];
    lancamentos = [...await repositorio.buscarLancamentos()];
    achados = [];
    perfilAtivo = PerfilDeAcesso.morador;
    modoEscuro = false;
    _leituras.clear();
    // Retiradas anteriores não são novidade.
    _alertasVistos
      ..clear()
      ..addAll(
        encomendas
            .where((e) => e.status == StatusEncomenda.retirada)
            .map((e) => 'encomenda:${e.id}:retirada'),
      );
    notifyListeners();
  }

  /// Recupera o que foi feito em sessões anteriores e liga a gravação.
  /// Um estado ilegível é ignorado, sem aplicar nada pela metade.
  Future<void> restaurarEstadoSalvo() async {
    final salvo = await Servicos.estadoLocal.carregar();
    try {
      if (salvo != null) _aplicar(salvo);
    } on Object {
      debugPrint('Estado salvo ignorado por estar em formato inesperado.');
    }
    persistenciaAtiva = true;
    super.notifyListeners();
  }

  void _aplicar(Json salvo) {
    final reservasSalvas = listaDeJson(salvo['reservas'], Reserva.deJson);
    final encomendasSalvas = listaDeJson(salvo['encomendas'], Encomenda.deJson);
    final entregasSalvas = listaDeJson(salvo['entregas'], Entrega.deJson);
    final visitantesSalvos = listaDeJson(salvo['visitantes'], Visitante.deJson);
    final solicitacoesSalvas = listaDeJson(
      salvo['solicitacoes'],
      Solicitacao.deJson,
    );
    final mensagensSalvas = listaDeJson(salvo['mensagens'], Mensagem.deJson);
    final contatosSalvos = listaDeJson(salvo['contatos'], Contato.deJson);
    final achadosSalvos = listaDeJson(salvo['achados'], Achado.deJson);
    final lancamentosSalvos = listaDeJson(
      salvo['lancamentos'],
      Lancamento.deJson,
    );
    final avisosSalvos = listaDeJson(salvo['avisosCriados'], Aviso.deJson);
    final perfil = PerfilDeAcesso.values.byName(salvo['perfil'] as String);
    final novoUsuario = Usuario(
      nome: salvo['nome'] as String,
      iniciais: salvo['iniciais'] as String,
      unidades: usuario.unidades,
    );

    usuario = novoUsuario;
    telefone = salvo['telefone'] as String;
    email = salvo['email'] as String;
    perfilAtivo = perfil;
    modoEscuro = salvo['modoEscuro'] as bool;
    _ultimoId = salvo['ultimoId'] as int;
    reservas = reservasSalvas;
    encomendas = encomendasSalvas;
    entregas = entregasSalvas;
    visitantes = visitantesSalvos;
    solicitacoes = solicitacoesSalvas;
    mensagens = mensagensSalvas;
    contatos = contatosSalvos;
    achados = achadosSalvos;
    lancamentos = lancamentosSalvos;
    avisos = [...avisos, ...avisosSalvos];
    preferencias = (salvo['preferencias'] as Map).cast<String, bool>();
    _leituras
      ..clear()
      ..addAll((salvo['leituras'] as Map).cast<String, bool>());
    _alertasVistos
      ..clear()
      ..addAll((salvo['alertasVistos'] as List).cast<String>());
  }

  Json get _estadoParaSalvar => {
    'versao': 1,
    'nome': usuario.nome,
    'iniciais': usuario.iniciais,
    'telefone': telefone,
    'email': email,
    'perfil': perfilAtivo.name,
    'modoEscuro': modoEscuro,
    'ultimoId': _ultimoId,
    'reservas': reservas.map((r) => r.paraJson()).toList(),
    'encomendas': encomendas.map((e) => e.paraJson()).toList(),
    'entregas': entregas.map((e) => e.paraJson()).toList(),
    'visitantes': visitantes.map((v) => v.paraJson()).toList(),
    'solicitacoes': solicitacoes.map((s) => s.paraJson()).toList(),
    'mensagens': mensagens.map((m) => m.paraJson()).toList(),
    'contatos': contatos.map((c) => c.paraJson()).toList(),
    'achados': achados.map((a) => a.paraJson()).toList(),
    'lancamentos': lancamentos.map((l) => l.paraJson()).toList(),
    'avisosCriados': avisos
        .where((a) => a.criadoNoApp)
        .map((a) => a.paraJson())
        .toList(),
    'preferencias': preferencias,
    'leituras': _leituras,
    'alertasVistos': _alertasVistos.toList(),
  };

  /// Toda mudança do app passa por aqui; várias seguidas gravam uma vez só.
  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!persistenciaAtiva || _salvamentoAgendado) return;
    _salvamentoAgendado = true;
    _ultimoSalvamento = _ultimoSalvamento.then((_) async {
      await Future<void>.delayed(Duration.zero);
      _salvamentoAgendado = false;
      try {
        await Servicos.estadoLocal.salvar(_estadoParaSalvar);
      } on Exception {
        // Sem espaço ou sem acesso: o app segue funcionando em memória.
      }
    });
  }

  /// Conclui quando tudo o que foi alterado estiver gravado.
  Future<void> aguardarSalvamento() => _ultimoSalvamento;

  void escolherPerfil(PerfilDeAcesso perfil) {
    perfilAtivo = perfil;
    notifyListeners();
  }

  void alternarModoEscuro(bool ativo) {
    modoEscuro = ativo;
    notifyListeners();
  }

  /// Portaria publica como PORTARIA; o síndico, como ADMINISTRAÇÃO.
  Aviso? publicarAviso({
    required CategoriaAviso categoria,
    required String titulo,
    required DateTime data,
    required String horario,
    required String descricao,
    required String local,
  }) {
    if (!Permissoes.publicarAvisos(perfilAtivo)) return null;
    final portaria = perfilAtivo == PerfilDeAcesso.portaria;
    final aviso = Aviso(
      id: novoId('aviso'),
      categoria: portaria ? CategoriaAviso.portaria : categoria,
      titulo: titulo,
      data: data,
      horario: horario,
      descricao: descricao,
      local: local,
      publicadoEm: agora,
      origem: portaria ? 'PORTARIA' : 'ADMINISTRAÇÃO',
      resumo: descricao,
      novo: true,
      criadoNoApp: true,
    );
    avisos.add(aviso);
    notifyListeners();
    return aviso;
  }

  bool excluirAviso(Aviso aviso) {
    if (!aviso.criadoNoApp || !Permissoes.publicarAvisos(perfilAtivo)) {
      return false;
    }
    avisos.remove(aviso);
    _leituras.remove(aviso.id);
    notifyListeners();
    return true;
  }

  /// O síndico registra o andamento, que entra no histórico da solicitação.
  bool atualizarSolicitacao(Solicitacao item, StatusSolicitacao status) {
    if (!Permissoes.atualizarSolicitacoes(perfilAtivo) ||
        item.status == status) {
      return false;
    }
    item
      ..status = status
      ..historico.add(
        EventoSolicitacao(
          data: agora,
          descricao: '${status.rotulo} (perfil Síndico, demonstração)',
        ),
      );
    notifyListeners();
    return true;
  }

  String get nome => usuario.nome;
  String get iniciais => usuario.iniciais;
  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  Cobranca? get cobrancaAtual =>
      cobrancasEmAberto.isEmpty ? null : cobrancasEmAberto.first;

  /// Avisos exibidos na seção "No seu condomínio".
  List<Aviso> get comunicados => avisos.where((a) => a.resumo != null).toList();

  /// [reservas] é mantida em ordem de início: a primeira que ainda não
  /// terminou é a próxima.
  Reserva? get proximaReserva {
    for (final reserva in reservas) {
      if (reserva.fimEm.isAfter(agora)) return reserva;
    }
    return null;
  }

  Cobranca? cobrancaPorId(String id) =>
      _porId(cobrancasEmAberto, (c) => c.id, id);

  Pagamento? pagamentoPorId(String id) => _porId(pagamentos, (p) => p.id, id);

  Solicitacao? get ultimaSolicitacao =>
      solicitacoes.isEmpty ? null : solicitacoes.last;

  Aviso? avisoPorId(String id) => _porId(avisos, (a) => a.id, id);

  bool avisoNaoLido(Aviso aviso) => _leituras[aviso.id] ?? aviso.naoLido(agora);

  void marcarAviso(Aviso aviso, {required bool naoLido}) {
    _leituras[aviso.id] = naoLido;
    notifyListeners();
  }

  /// Central de notificações, respeitando as preferências do morador.
  List<Alerta> get alertas => [
    if (preferencias['Avisos'] ?? true)
      for (final aviso in avisos.where(avisoNaoLido))
        Alerta(
          chave: 'aviso:${aviso.id}',
          tipo: TipoAlerta.aviso,
          titulo: aviso.titulo,
          detalhe: 'Aviso não lido',
          itemId: aviso.id,
        ),
    if (preferencias['Encomendas'] ?? true)
      for (final encomenda in encomendas) ?_alertaDaEncomenda(encomenda),
    if (preferencias['Entregas'] ?? true)
      for (final entrega in entregas)
        if (!_alertasVistos.contains(alertaDaEntrega(entrega).chave))
          alertaDaEntrega(entrega),
    if (preferencias['Financeiro'] ?? true)
      for (final cobranca in cobrancasEmAberto)
        if (cobranca.diasParaVencer(agora) <= _diasDeAlertaDeVencimento)
          Alerta(
            chave: 'cobranca:${cobranca.id}',
            tipo: TipoAlerta.financeiro,
            titulo: cobranca.titulo,
            detalhe: prazoDeVencimento(cobranca.diasParaVencer(agora)),
            itemId: cobranca.id,
          ),
  ];

  /// Cada encomenda tem um único alerta por vez: nova, aguardando ou retirada.
  Alerta? _alertaDaEncomenda(Encomenda encomenda) {
    Alerta alerta(String evento, String titulo, {bool dispensavel = true}) =>
        Alerta(
          chave: 'encomenda:${encomenda.id}:$evento',
          tipo: TipoAlerta.encomenda,
          titulo: titulo,
          detalhe: encomenda.titulo,
          itemId: encomenda.id,
          dispensavel: dispensavel,
        );

    if (encomenda.status == StatusEncomenda.retirada) {
      final retirada = alerta('retirada', 'Encomenda retirada');
      return _alertasVistos.contains(retirada.chave) ? null : retirada;
    }
    final nova = alerta('nova', 'Nova encomenda recebida');
    return _alertasVistos.contains(nova.chave)
        ? alerta('aguardando', 'Aguardando retirada', dispensavel: false)
        : nova;
  }

  bool get temAlertas => alertas.isNotEmpty;

  void marcarAlertaVisto(Alerta alerta) {
    if (!alerta.dispensavel) return;
    _alertasVistos.add(alerta.chave);
    notifyListeners();
  }

  bool registrarEncomenda(String titulo) {
    if (!Permissoes.registrarEncomendas(perfilAtivo)) return false;
    encomendas.add(
      Encomenda(
        id: novoId('encomenda'),
        titulo: titulo,
        local: 'Portaria',
        recebidaEm: agora,
        status: StatusEncomenda.pendente,
      ),
    );
    notifyListeners();
    return true;
  }

  Future<void> salvarFotoPerfil(Uint8List bytes) async {
    await Servicos.fotoPerfil.salvar(bytes);
    fotoPerfil = bytes;
    notifyListeners();
  }

  Future<void> removerFotoPerfil() async {
    await Servicos.fotoPerfil.remover();
    fotoPerfil = null;
    notifyListeners();
  }

  T? _porId<T>(List<T> itens, String Function(T) idDe, String id) {
    for (final item in itens) {
      if (idDe(item) == id) return item;
    }
    return null;
  }

  /// Mensagem do impedimento, ou null quando a reserva pode ser feita.
  String? validarReserva(Reserva item) {
    if (item.inicioEm.isBefore(agora)) {
      return 'Escolha uma data e um horário futuros.';
    }
    final conflito = reservas.any(
      (r) =>
          r.espaco == item.espaco &&
          item.inicioEm.isBefore(r.fimEm) &&
          item.fimEm.isAfter(r.inicioEm),
    );
    return conflito ? 'Já existe uma reserva local nesse horário.' : null;
  }

  void atualizarPerfil(String novoNome, String novoTelefone, String novoEmail) {
    usuario = Usuario(
      nome: novoNome,
      iniciais: novoNome == nome ? iniciais : _iniciaisDe(novoNome),
      unidades: usuario.unidades,
    );
    telefone = novoTelefone;
    email = novoEmail;
    notifyListeners();
  }

  String _iniciaisDe(String nomeCompleto) {
    final partes = nomeCompleto.trim().split(RegExp(r'\s+'));
    final letras = partes.length == 1
        ? [partes.first]
        : [partes.first, partes.last];
    return letras.map((p) => p.characters.first.toUpperCase()).join();
  }

  void adicionarReserva(Reserva item) {
    reservas
      ..add(item)
      ..sort((a, b) => a.inicioEm.compareTo(b.inicioEm));
    notifyListeners();
  }

  void cancelarReserva(Reserva item) {
    if (!item.podeCancelar(agora)) return;
    reservas.remove(item);
    notifyListeners();
  }

  void marcarRetirada(Encomenda item) {
    item
      ..status = StatusEncomenda.retirada
      ..retiradaEm = agora;
    notifyListeners();
  }

  Encomenda? encomendaPorId(String id) => _porId(encomendas, (e) => e.id, id);

  Visitante? visitantePorId(String id) => _porId(visitantes, (v) => v.id, id);

  /// Mensagem do impedimento, ou null quando a autorização pode ser criada.
  String? validarVisitante(String nome, DateTime dia) {
    final repetido = visitantes.any(
      (v) =>
          v.status == StatusVisitante.autorizado &&
          v.nome.toLowerCase() == nome.toLowerCase() &&
          diasEntre(v.dataDaVisita, dia) == 0,
    );
    return repetido ? 'Este visitante já está autorizado nessa data.' : null;
  }

  void adicionarVisitante(Visitante item) {
    visitantes.add(item);
    notifyListeners();
  }

  void cancelarVisitante(Visitante item) {
    item.status = StatusVisitante.cancelado;
    notifyListeners();
  }

  /// Id local dos itens criados no app, único dentro da sessão.
  @override
  String novoId(String prefixo) => '$prefixo-local-${++_ultimoId}';

  Solicitacao? solicitacaoPorId(String id) =>
      _porId(solicitacoes, (s) => s.id, id);

  void adicionarSolicitacao(Solicitacao item) {
    solicitacoes.add(item);
    notifyListeners();
  }

  void enviarMensagem(String texto) {
    mensagens.add(Mensagem(texto: texto));
    notifyListeners();
  }

  void alternarPreferencia(String chave, bool valor) {
    preferencias[chave] = valor;
    notifyListeners();
  }

  /// Recalcula o que depende da hora (ao voltar para o app, por exemplo).
  void atualizarHorario() => notifyListeners();
}
