import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/data/repositories/siscon_repository.dart';

export 'package:siscon_mobile/data/models/models.dart';

/// Estado demonstrativo em memória: não substitui uma API ou banco de dados.
class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._();
  AppStore._();

  /// Fonte da hora atual; os testes substituem para fixar o momento.
  DateTime Function() relogio = DateTime.now;
  DateTime get agora => relogio();

  Usuario usuario = const Usuario(
    nome: '',
    iniciais: '',
    condominio: '',
    unidade: '',
  );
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
    visitantes = [...await repositorio.buscarVisitantes()];
    solicitacoes = [...await repositorio.buscarSolicitacoes()];
    mensagens = [...await repositorio.buscarMensagens()];
    preferencias = {...await repositorio.buscarPreferencias()};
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

  Solicitacao? get ultimaSolicitacao =>
      solicitacoes.isEmpty ? null : solicitacoes.last;

  bool get temAlertas =>
      avisos.any((a) => a.naoLido(agora)) ||
      encomendas.any((e) => e.status == StatusEncomenda.pendente);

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
      condominio: usuario.condominio,
      unidade: usuario.unidade,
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
    reservas.remove(item);
    notifyListeners();
  }

  void marcarRetirada(Encomenda item) {
    item.status = StatusEncomenda.retirada;
    notifyListeners();
  }

  void adicionarVisitante(Visitante item) {
    visitantes.add(item);
    notifyListeners();
  }

  void revogarVisitante(Visitante item) {
    item.status = StatusVisitante.revogado;
    notifyListeners();
  }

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
