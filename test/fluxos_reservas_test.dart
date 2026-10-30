import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  Future<void> abrirReservas(WidgetTester tester) async {
    usarTela(tester, telaAlta);
    fixarHorario(DateTime(2026, 10, 30, 9));
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Reservas'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> aceitarSeletores(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('Consultar espaços lista todos e reserva o escolhido', (
    tester,
  ) async {
    await abrirReservas(tester);

    await tester.tap(find.text('Consultar espaços'));
    await tester.pumpAndSettle();
    final lista = find.byType(BottomSheet);
    for (final espaco in store.espacos) {
      expect(
        find.descendant(of: lista, matching: find.text(espaco.nome)),
        findsOneWidget,
      );
    }

    await tester.tap(
      find.descendant(of: lista, matching: find.text('Quadra poliesportiva')),
    );
    await tester.pumpAndSettle();
    await aceitarSeletores(tester);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(store.proximaReserva?.espaco, 'Quadra poliesportiva');
  });

  testWidgets('recusa conflito no mesmo espaço pelo fluxo da tela', (
    tester,
  ) async {
    store.adicionarReserva(
      reserva('Churrasqueira', DateTime(2026, 10, 30), 13, 15),
    );
    await abrirReservas(tester);

    await tester.tap(find.text('Consultar datas ›').first);
    await tester.pumpAndSettle();
    await aceitarSeletores(tester);

    expect(find.text('Já existe uma reserva local nesse horário.'), findsOne);
    expect(find.text('Solicitar reserva'), findsNothing);
  });

  testWidgets('cancelar reserva futura atualiza a lista e o Início', (
    tester,
  ) async {
    store.adicionarReserva(
      reserva('Churrasqueira', DateTime(2026, 11, 2), 14, 16),
    );
    await abrirReservas(tester);

    await tester.tap(find.text('Minhas reservas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cancelar reserva local'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar reserva').last);
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma reserva criada nesta sessão.'), findsOneWidget);
    expect(store.proximaReserva, isNull);

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Início'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma reserva agendada'), findsOneWidget);
  });

  testWidgets('reserva encerrada ou em andamento não mostra cancelamento', (
    tester,
  ) async {
    store.adicionarReserva(reserva('Salão', DateTime(2026, 10, 30), 7, 8));
    store.adicionarReserva(reserva('Quadra', DateTime(2026, 10, 30), 8, 10));
    await abrirReservas(tester);

    await tester.tap(find.text('Minhas reservas'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Encerrada'), findsOneWidget);
    expect(find.textContaining('Em andamento'), findsOneWidget);
    expect(find.byTooltip('Cancelar reserva local'), findsNothing);
  });

  test('store não cancela reserva já iniciada', () {
    fixarHorario(DateTime(2026, 10, 30, 9));
    final emAndamento = reserva('Quadra', DateTime(2026, 10, 30), 8, 10);
    store.adicionarReserva(emAndamento);

    store.cancelarReserva(emAndamento);

    expect(store.reservas, contains(emAndamento));
  });
}
