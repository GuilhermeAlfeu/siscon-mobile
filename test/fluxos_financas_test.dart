import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  Future<void> abrirApp(WidgetTester tester, DateTime agora) async {
    usarTela(tester, telaAlta);
    fixarHorario(agora);
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> abrirFinancas(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Finanças'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('cartão do Início abre os detalhes da cobrança', (tester) async {
    await abrirApp(tester, DateTime(2026, 10, 30, 9));

    await tester.tap(find.text('Ver detalhes da cobrança'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 685,00'), findsWidgets);
    expect(find.text('Cota condominial'), findsOneWidget);
    expect(find.text('Faltam 6 dias para o vencimento'), findsOneWidget);
  });

  testWidgets('cobrança vencida aparece como vencida nos detalhes', (
    tester,
  ) async {
    await abrirApp(tester, DateTime(2026, 11, 8, 9));

    await tester.tap(find.text('Ver detalhes da cobrança'));
    await tester.pumpAndSettle();

    expect(find.text('Vencida'), findsWidgets);
    expect(find.text('Vencida há 3 dias'), findsWidgets);
  });

  testWidgets('boleto e pagamento só explicam a integração futura', (
    tester,
  ) async {
    await abrirApp(tester, DateTime(2026, 10, 30, 9));
    await tester.tap(find.text('Ver detalhes da cobrança'));
    await tester.pumpAndSettle();
    final abertasAntes = store.cobrancasEmAberto.length;
    final pagamentosAntes = store.pagamentos.length;

    await tester.tap(find.text('Ver boleto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhum boleto é gerado'), findsOneWidget);
    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pagar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhum pagamento é realizado'), findsOneWidget);
    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();

    expect(store.cobrancasEmAberto.length, abertasAntes);
    expect(store.pagamentos.length, pagamentosAntes);
    expect(find.text('Pago'), findsNothing);
  });

  testWidgets('pagamento mostra detalhes sem se apresentar como comprovante', (
    tester,
  ) async {
    await abrirApp(tester, DateTime(2026, 10, 30, 9));
    await abrirFinancas(tester);

    await tester.tap(find.text('Setembro 2026'));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 672,50'), findsOneWidget);
    expect(find.text('04/09/2026'), findsOneWidget);
    expect(find.textContaining('não é um comprovante'), findsOneWidget);

    await tester.tap(find.text('Baixar comprovante'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhum comprovante é gerado'), findsOneWidget);
  });

  testWidgets('filtro de ano e histórico completo indicam a dependência', (
    tester,
  ) async {
    await abrirApp(tester, DateTime(2026, 10, 30, 9));
    await abrirFinancas(tester);

    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    expect(find.textContaining('depende da integração'), findsOneWidget);
    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver todos os pagamentos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('depende da integração'), findsOneWidget);
  });

  testWidgets('alerta de vencimento abre a cobrança', (tester) async {
    await abrirApp(tester, DateTime(2026, 10, 30, 9));
    await tester.tap(find.byIcon(Icons.notifications_none));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Faltam 6 dias para o vencimento'));
    await tester.pumpAndSettle();

    expect(find.text('Composição'), findsOneWidget);
  });
}
