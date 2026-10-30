import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';

import 'helpers.dart';

void main() {
  carregarDadosAntesDeCadaTeste();

  testWidgets('Abre na tela Início e navega para Finanças', (tester) async {
    usarTela(tester, telaAlta);
    fixarHorario(DateTime(2026, 10, 30, 9));

    await tester.pumpWidget(const SisconApp());

    expect(find.text('Bom dia, Ana.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Histórico de pagamentos'), findsOneWidget);
  });
}
