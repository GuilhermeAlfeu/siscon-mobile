import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

Future<void> _abrirDialogo(
  WidgetTester tester,
  String servico,
  String botao,
) async {
  usarTela(tester, telaAlta);

  await tester.pumpWidget(const SisconApp());
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(servico));
  await tester.pumpAndSettle();
  await tester.tap(find.text(botao));
  await tester.pumpAndSettle();
}

void main() {
  carregarDadosAntesDeCadaTeste();

  final store = AppStore.instance;

  testWidgets('Cancelar novo visitante fecha sem erro e sem salvar', (
    tester,
  ) async {
    final antes = store.visitantes.length;
    await _abrirDialogo(tester, 'Visitantes', 'Novo visitante');

    await tester.enterText(find.byType(TextField).first, 'João');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(store.visitantes.length, antes);
  });

  testWidgets('Autorizar visitante adiciona o registro', (tester) async {
    await _abrirDialogo(tester, 'Visitantes', 'Novo visitante');

    await tester.enterText(find.byType(TextField).first, 'João');
    await tester.tap(find.text('Autorizar'));
    await tester.pumpAndSettle();

    expect(store.visitantes.last.nome, 'João');
    expect(find.textContaining('Autorizado'), findsOneWidget);
  });

  testWidgets('Cancelar nova solicitação fecha sem erro e sem salvar', (
    tester,
  ) async {
    final antes = store.solicitacoes.length;
    await _abrirDialogo(tester, 'Manutenção', 'Nova solicitação');

    await tester.enterText(find.byType(TextField).first, 'Garagem');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(store.solicitacoes.length, antes);
  });

  testWidgets('Enviar solicitação adiciona o registro', (tester) async {
    await _abrirDialogo(tester, 'Manutenção', 'Nova solicitação');

    await tester.enterText(find.byType(TextField).at(0), 'Subsolo');
    await tester.enterText(find.byType(TextField).at(1), 'Garagem');
    await tester.enterText(find.byType(TextField).last, 'Lâmpada queimada');
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();

    expect(store.solicitacoes.last.titulo, 'Garagem');
    expect(store.solicitacoes.last.status, StatusSolicitacao.aberta);
  });
}
