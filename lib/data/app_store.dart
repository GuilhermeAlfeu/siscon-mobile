import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/estado/estado_de_entregas.dart';
import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/data/repositories/siscon_repository.dart';

export 'package:siscon_mobile/data/models/models.dart';

/// Estado demonstrativo em memória: não substitui uma API ou banco de dados.
class AppStore extends ChangeNotifier with EstadoDeEntregas {
  static final AppStore instance = AppStore._();
  AppStore._();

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

  /// Demonstração: uma encomenda real só seria registrada pela portaria.
  void simularNovaEncomenda() {
    encomendas.add(
      Encomenda(
        id: novoId('encomenda'),
        titulo: 'Encomenda de demonstração',
        local: 'Portaria',
        recebidaEm: agora,
        status: StatusEncomenda.pendente,
      ),
    );
    notifyListeners();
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
