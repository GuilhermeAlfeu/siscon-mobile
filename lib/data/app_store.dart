import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/mock_data.dart';
import 'package:siscon_mobile/data/models.dart';

class ReservaItem {
  ReservaItem(this.espaco, this.data, this.inicio, this.fim);
  final String espaco;
  final DateTime data;
  final TimeOfDay inicio, fim;

  DateTime get inicioEm => _em(inicio);
  DateTime get fimEm => _em(fim);
  DateTime _em(TimeOfDay hora) => DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
}

class Registro {
  Registro(this.titulo, this.detalhe, this.status, {this.extra = ''});
  final String titulo, detalhe, extra;
  String status;
}

/// Estado demonstrativo em memória: não substitui uma API ou banco de dados.
class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._();
  AppStore._();

  /// Fonte da hora atual; os testes substituem para fixar o momento.
  DateTime Function() relogio = DateTime.now;
  DateTime get agora => relogio();

  String nome = MockData.usuario.nome;
  String iniciais = MockData.usuario.iniciais;
  String telefone = '';
  String email = '';
  final reservas = <ReservaItem>[];
  final encomendas = <Registro>[
    Registro('Encomenda na portaria', 'Recebida hoje · Portaria', 'Pendente'),
    Registro('Pacote retirado', 'Retirado anteriormente', 'Retirada'),
  ];
  final visitantes = <Registro>[];
  final manutencoes = <Registro>[
    Registro('Iluminação da garagem', 'Solicitação #1042 (exemplo demonstrativo).', 'Em atendimento', extra: 'Elétrica'),
  ];
  final mensagens = <String>['Olá! Este é um canal demonstrativo de contato com a administração.'];
  final preferencias = <String, bool>{'Avisos': true, 'Reservas': true, 'Encomendas': true, 'Financeiro': true};

  Usuario get usuario => Usuario(nome: nome, iniciais: iniciais, condominio: MockData.usuario.condominio, unidade: MockData.usuario.unidade);
  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  /// [reservas] é mantida em ordem de início: a primeira que ainda não
  /// terminou é a próxima.
  ReservaItem? get proximaReserva {
    for (final reserva in reservas) {
      if (reserva.fimEm.isAfter(agora)) return reserva;
    }
    return null;
  }

  Registro? get ultimaSolicitacao => manutencoes.isEmpty ? null : manutencoes.last;

  bool get temAlertas => MockData.avisos.any((a) => a.naoLido(agora)) || encomendas.any((e) => e.status == 'Pendente');

  /// Mensagem do impedimento, ou null quando a reserva pode ser feita.
  String? validarReserva(ReservaItem item) {
    if (item.inicioEm.isBefore(agora)) return 'Escolha uma data e um horário futuros.';
    final conflito = reservas.any((r) => r.espaco == item.espaco && item.inicioEm.isBefore(r.fimEm) && item.fimEm.isAfter(r.inicioEm));
    return conflito ? 'Já existe uma reserva local nesse horário.' : null;
  }

  void atualizarPerfil(String novoNome, String novoTelefone, String novoEmail) {
    if (novoNome != nome) iniciais = _iniciaisDe(novoNome);
    nome = novoNome;
    telefone = novoTelefone;
    email = novoEmail;
    notifyListeners();
  }

  String _iniciaisDe(String nomeCompleto) {
    final partes = nomeCompleto.trim().split(RegExp(r'\s+'));
    final letras = partes.length == 1 ? [partes.first] : [partes.first, partes.last];
    return letras.map((p) => p.characters.first.toUpperCase()).join();
  }

  void adicionarReserva(ReservaItem item) {
    reservas
      ..add(item)
      ..sort((a, b) => a.inicioEm.compareTo(b.inicioEm));
    notifyListeners();
  }

  void cancelarReserva(ReservaItem item) {reservas.remove(item); notifyListeners();}
  void adicionarVisitante(Registro item) {visitantes.add(item); notifyListeners();}
  void adicionarManutencao(Registro item) {manutencoes.add(item); notifyListeners();}
  void atualizarStatus(Registro item, String status) {item.status = status; notifyListeners();}
  void enviarMensagem(String texto) {mensagens.add(texto); notifyListeners();}
  void alternarPreferencia(String chave, bool valor) {preferencias[chave] = valor; notifyListeners();}

  /// Recalcula o que depende da hora (ao voltar para o app, por exemplo).
  void atualizarHorario() => notifyListeners();
}
