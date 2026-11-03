import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/core/services/estado_local_storage.dart';
import 'package:siscon_mobile/core/services/foto_perfil_storage.dart';
import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/data/repositories/mock_siscon_repository.dart';

/// Substitui o armazenamento real nos testes.
class FotoEmMemoria implements FotoPerfilStorage {
  Uint8List? bytes;

  @override
  Future<Uint8List?> carregar() async => bytes;

  @override
  Future<void> remover() async => bytes = null;

  @override
  Future<void> salvar(Uint8List novos) async => bytes = novos;
}

class EstadoEmMemoria implements EstadoLocalStorage {
  Map<String, dynamic>? salvo;

  @override
  Future<Map<String, dynamic>?> carregar() async => salvo;

  // Passa por JSON para testar a mesma conversão do arquivo real.
  @override
  Future<void> salvar(Map<String, dynamic> estado) async =>
      salvo = jsonDecode(jsonEncode(estado)) as Map<String, dynamic>;
}

/// Devolve o store ao estado inicial antes de cada teste.
void carregarDadosAntesDeCadaTeste() {
  setUp(() {
    final store = AppStore.instance..persistenciaAtiva = false;
    Servicos.fotoPerfil = FotoEmMemoria();
    Servicos.estadoLocal = EstadoEmMemoria();
    return store.carregar(MockSisconRepository());
  });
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
