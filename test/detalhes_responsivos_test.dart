import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  Future<BuildContext> abrirApp(WidgetTester tester) async {
    usarTela(tester, const Size(320, 900));
    fixarHorario(DateTime(2026, 10, 30, 9));
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
    return tester.element(find.byType(NavigationBar));
  }

  final rotas = {
    AppRoutes.avisoDetalhe: () => store.avisos.first.id,
    AppRoutes.encomendaDetalhe: () => store.encomendas.first.id,
    AppRoutes.solicitacaoDetalhe: () => store.solicitacoes.first.id,
    AppRoutes.cobrancaDetalhe: () => store.cobrancasEmAberto.first.id,
    AppRoutes.pagamentoDetalhe: () => store.pagamentos.first.id,
  };

  for (final MapEntry(key: rota, value: id) in rotas.entries) {
    testWidgets('$rota sem overflow em 320 px', (tester) async {
      final context = await abrirApp(tester);

      Navigator.pushNamed(context, rota, arguments: id());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Item não encontrado.'), findsNothing);
    });

    testWidgets('$rota com id inexistente não quebra', (tester) async {
      final context = await abrirApp(tester);

      Navigator.pushNamed(context, rota, arguments: 'inexistente');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Item não encontrado.'), findsOneWidget);
    });
  }

  testWidgets('visitante sem overflow em 320 px', (tester) async {
    final context = await abrirApp(tester);
    final visitante = Visitante(
      id: 'v1',
      nome: 'Marta Reis',
      dataDaVisita: DateTime(2026, 10, 31),
    );
    store.adicionarVisitante(visitante);

    Navigator.pushNamed(
      context,
      AppRoutes.visitanteDetalhe,
      arguments: visitante.id,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Marta Reis'), findsOneWidget);
  });
}
