import 'package:flutter/material.dart';

class ReservaItem {
  ReservaItem(this.espaco, this.data, this.inicio, this.fim);
  final String espaco;
  final DateTime data;
  final TimeOfDay inicio, fim;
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
  String nome = 'Morador SISCON';
  String telefone = '';
  String email = '';
  final reservas = <ReservaItem>[];
  final encomendas = <Registro>[
    Registro('Encomenda na portaria', 'Recebida hoje · Portaria', 'Pendente'),
    Registro('Pacote retirado', 'Retirado anteriormente', 'Retirada'),
  ];
  final visitantes = <Registro>[];
  final manutencoes = <Registro>[];
  final mensagens = <String>['Olá! Este é um canal demonstrativo de contato com a administração.'];
  final preferencias = <String, bool>{'Avisos': true, 'Reservas': true, 'Encomendas': true, 'Financeiro': true};
  void atualizarPerfil(String novoNome, String novoTelefone, String novoEmail) {nome = novoNome; telefone = novoTelefone; email = novoEmail; notifyListeners();}
  void adicionarReserva(ReservaItem item) {reservas.add(item); notifyListeners();}
  void cancelarReserva(ReservaItem item) {reservas.remove(item); notifyListeners();}
  void adicionarVisitante(Registro item) {visitantes.add(item); notifyListeners();}
  void adicionarManutencao(Registro item) {manutencoes.add(item); notifyListeners();}
  void atualizarStatus(Registro item, String status) {item.status = status; notifyListeners();}
  void enviarMensagem(String texto) {mensagens.add(texto); notifyListeners();}
  void alternarPreferencia(String chave, bool valor) {preferencias[chave] = valor; notifyListeners();}
}
