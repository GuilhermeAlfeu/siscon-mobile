import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/mock_data.dart';

/// Fixa o relógio e devolve o store ao estado inicial ao final do teste.
void fixarHorario(DateTime agora) {
  final store = AppStore.instance;
  store.relogio = () => agora;
  addTearDown(() {
    store.relogio = DateTime.now;
    store.reservas.clear();
    store.nome = MockData.usuario.nome;
    store.iniciais = MockData.usuario.iniciais;
  });
}

void usarTela(WidgetTester tester, Size tamanho) {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const telaAlta = Size(412, 1600);

ReservaItem reserva(String espaco, DateTime dia, int inicio, int fim) =>
    ReservaItem(
      espaco,
      dia,
      TimeOfDay(hour: inicio, minute: 0),
      TimeOfDay(hour: fim, minute: 0),
    );
