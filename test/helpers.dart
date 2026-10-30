import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/repositories/mock_siscon_repository.dart';

/// Devolve o store ao estado inicial antes de cada teste.
void carregarDadosAntesDeCadaTeste() {
  setUp(() => AppStore.instance.carregar(MockSisconRepository()));
}

/// Fixa o relógio até o final do teste.
void fixarHorario(DateTime agora) {
  final store = AppStore.instance;
  store.relogio = () => agora;
  addTearDown(() => store.relogio = DateTime.now);
}

void usarTela(WidgetTester tester, Size tamanho) {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const telaAlta = Size(412, 1600);

Reserva reserva(String espaco, DateTime dia, int inicio, int fim) => Reserva(
  espaco,
  dia,
  TimeOfDay(hour: inicio, minute: 0),
  TimeOfDay(hour: fim, minute: 0),
);
