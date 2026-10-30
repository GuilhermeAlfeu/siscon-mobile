import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  Future<void> abrirApp(WidgetTester tester, DateTime agora) async {
    usarTela(tester, const Size(412, 1800));
    fixarHorario(agora);
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> abrirAba(WidgetTester tester, String aba) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(aba)),
    );
    await tester.pumpAndSettle();
  }

  group('Avisos', () {
    testWidgets('abrir detalhe marca como lido e atualiza os contadores', (
      tester,
    ) async {
      await abrirApp(tester, DateTime(2026, 10, 27, 9));
      await abrirAba(tester, 'Avisos');
      expect(find.text('1 novo'), findsOneWidget);
      expect(find.text('Não lidos · 1'), findsOneWidget);

      await tester.tap(find.text('Limpeza da caixa d\'água'));
      await tester.pumpAndSettle();
      expect(find.text('Abastecimento suspenso em todos os blocos'), findsOne);
      expect(find.text('Marcar como não lido'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('1 novo'), findsNothing);
      expect(find.text('Não lidos · 0'), findsOneWidget);
    });

    testWidgets('marcar como não lido volta a contar, inclusive encerrado', (
      tester,
    ) async {
      await abrirApp(tester, DateTime(2026, 10, 30, 9));
      await abrirAba(tester, 'Avisos');
      expect(find.text('Não lidos · 0'), findsOneWidget);

      await tester.tap(find.text('Assembleia de moradores'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marcar como não lido'));
      await tester.pumpAndSettle();
      expect(find.text('Marcar como lido'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Não lidos · 1'), findsOneWidget);
      await tester.tap(find.text('Não lidos · 1'));
      await tester.pumpAndSettle();
      expect(find.text('Assembleia de moradores'), findsOneWidget);
      expect(find.text('Cuidado com os jardins'), findsNothing);
    });

    testWidgets('comunicado do Início abre o detalhe', (tester) async {
      await abrirApp(tester, DateTime(2026, 10, 27, 9));

      await tester.tap(find.text('Assembleia de moradores'));
      await tester.pumpAndSettle();

      expect(find.text('Marcar como não lido'), findsOneWidget);
    });
  });

  group('Notificações', () {
    testWidgets('aviso não lido aparece e some depois de aberto', (
      tester,
    ) async {
      await abrirApp(tester, DateTime(2026, 10, 27, 9));
      await tester.tap(find.byIcon(Icons.notifications_none));
      await tester.pumpAndSettle();
      expect(find.text('Aviso não lido'), findsOneWidget);

      await tester.tap(find.text('Aviso não lido'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Aviso não lido'), findsNothing);
    });

    test('preferências desligam cada tipo de alerta', () {
      fixarHorario(DateTime(2026, 10, 27, 9));
      expect(store.alertas.map((a) => a.tipo).toSet(), {
        TipoAlerta.aviso,
        TipoAlerta.encomenda,
      });

      store.alternarPreferencia('Avisos', false);
      store.alternarPreferencia('Encomendas', false);

      expect(store.alertas, isEmpty);
      expect(store.temAlertas, isFalse);
    });

    test('cobrança só alerta perto do vencimento', () {
      fixarHorario(DateTime(2026, 10, 28, 9));
      expect(
        store.alertas.any((a) => a.tipo == TipoAlerta.financeiro),
        isFalse,
      );

      fixarHorario(DateTime(2026, 10, 29, 9));
      expect(store.alertas.any((a) => a.tipo == TipoAlerta.financeiro), isTrue);
    });
  });
}
