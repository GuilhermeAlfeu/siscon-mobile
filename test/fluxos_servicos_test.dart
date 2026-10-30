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
    usarTela(tester, const Size(412, 1800));
    fixarHorario(DateTime(2026, 10, 30, 9));
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
    return tester.element(find.byType(NavigationBar));
  }

  Future<void> abrirRota(WidgetTester tester, String rota) async {
    final context = await abrirApp(tester);
    Navigator.pushNamed(context, rota);
    await tester.pumpAndSettle();
  }

  group('Encomendas', () {
    testWidgets('detalhe registra a retirada com data e some do alerta', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.encomendas);
      expect(store.alertas.any((a) => a.tipo == TipoAlerta.encomenda), isTrue);

      await tester.tap(find.text('Encomenda na portaria'));
      await tester.pumpAndSettle();
      expect(find.text('Pendente'), findsOneWidget);

      await tester.tap(find.text('Registrar retirada'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar'));
      await tester.pumpAndSettle();

      expect(find.text('Retirada'), findsOneWidget);
      expect(find.text('30/10/2026 às 09:00'), findsOneWidget);
      expect(find.text('Registrar retirada'), findsNothing);
      expect(
        store.alertas.any((a) => a.titulo == 'Encomenda retirada'),
        isTrue,
      );
    });

    testWidgets('voltar na confirmação não registra', (tester) async {
      await abrirRota(tester, AppRoutes.encomendas);

      await tester.tap(find.text('Marcar retirada'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();

      expect(store.encomendas.first.status, StatusEncomenda.pendente);
      expect(store.encomendas.first.retiradaEm, isNull);
    });

    testWidgets('alerta abre a encomenda', (tester) async {
      await abrirRota(tester, AppRoutes.notificacoes);

      await tester.tap(find.text('Nova encomenda recebida'));
      await tester.pumpAndSettle();

      expect(find.text('Local de retirada'), findsOneWidget);
    });
  });

  group('Manutenção', () {
    Future<void> criar(WidgetTester tester) async {
      await tester.tap(find.text('Nova solicitação'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Hall do bloco B');
      await tester.enterText(find.byType(TextField).at(1), 'Vazamento');
      await tester.enterText(find.byType(TextField).at(2), 'Teto pingando');
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();
    }

    testWidgets('exige local, assunto e descrição', (tester) async {
      await abrirRota(tester, AppRoutes.manutencao);
      final antes = store.solicitacoes.length;

      await tester.tap(find.text('Nova solicitação'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), 'Vazamento');
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(store.solicitacoes.length, antes);
      expect(find.text('Preencha local, assunto e descrição.'), findsOneWidget);
    });

    testWidgets('nova solicitação abre detalhes com histórico próprio', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.manutencao);
      await criar(tester);

      await tester.tap(find.text('Vazamento'));
      await tester.pumpAndSettle();

      expect(find.text('Hall do bloco B'), findsOneWidget);
      expect(find.text('Aberta'), findsOneWidget);
      expect(
        find.text('Solicitação registrada neste aparelho'),
        findsOneWidget,
      );
      expect(find.text('30/10/2026 às 09:00'), findsOneWidget);
      expect(find.textContaining('Em atendimento'), findsNothing);
    });

    testWidgets('nova solicitação aparece no Início e abre o detalhe', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.manutencao);
      await criar(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Sua solicitação foi aberta'), findsOneWidget);
      expect(find.text('Elétrica · Vazamento'), findsOneWidget);

      await tester.tap(find.text('Sua solicitação foi aberta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazamento'));
      await tester.pumpAndSettle();
      expect(find.text('Histórico'), findsOneWidget);
    });

    test('nenhuma ação do app muda o status da solicitação', () {
      final exemplo = store.solicitacoes.first;

      expect(exemplo.status, StatusSolicitacao.emAtendimento);
      expect(exemplo.historico, hasLength(2));
    });
  });

  group('Visitantes', () {
    Future<void> cadastrar(WidgetTester tester, String nome) async {
      await tester.tap(find.text('Novo visitante'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), nome);
      await tester.enterText(find.byType(TextField).at(1), 'RG 123');
      await tester.enterText(find.byType(TextField).at(2), 'Técnico');
      await tester.tap(find.text('Autorizar'));
      await tester.pumpAndSettle();
    }

    testWidgets('cadastro aparece com detalhes e pode ser cancelado', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.visitantes);
      await cadastrar(tester, 'Marta Reis');
      expect(find.text('Próximas visitas'), findsOneWidget);

      await tester.tap(find.text('Marta Reis'));
      await tester.pumpAndSettle();
      expect(find.text('RG 123'), findsOneWidget);
      expect(find.text('Técnico'), findsOneWidget);

      await tester.tap(find.text('Cancelar autorização'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar autorização').last);
      await tester.pumpAndSettle();

      expect(find.text('Cancelado'), findsOneWidget);
      expect(find.text('Cancelar autorização'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Encerradas'), findsOneWidget);
    });

    testWidgets('não repete a mesma autorização na mesma data', (tester) async {
      await abrirRota(tester, AppRoutes.visitantes);
      await cadastrar(tester, 'Marta Reis');
      await cadastrar(tester, 'marta reis');

      expect(store.visitantes, hasLength(1));
      expect(
        find.text('Este visitante já está autorizado nessa data.'),
        findsOneWidget,
      );
    });

    test('autorização passada expira e não pode ser cancelada', () {
      fixarHorario(DateTime(2026, 10, 30, 9));
      final visita = Visitante(
        id: 'v',
        nome: 'Marta',
        dataDaVisita: DateTime(2026, 10, 29),
      );

      expect(visita.situacao(store.agora), 'Expirado');
      expect(visita.podeCancelar(store.agora), isFalse);
      expect(visita.podeCancelar(DateTime(2026, 10, 29, 23)), isTrue);
    });
  });
}
