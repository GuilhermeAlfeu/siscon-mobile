import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  final inicio = DateTime(2026, 10, 30, 9);

  Future<void> abrirApp(WidgetTester tester, {Size tela = telaAlta}) async {
    usarTela(tester, tela);
    fixarHorario(inicio);
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> abrirRota(
    WidgetTester tester,
    String rota, {
    Object? argumento,
    Size tela = telaAlta,
  }) async {
    await abrirApp(tester, tela: tela);
    Navigator.pushNamed(
      tester.element(find.byType(NavigationBar)),
      rota,
      arguments: argumento,
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrirAba(WidgetTester tester, String aba) async {
    await tester.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text(aba)),
    );
    await tester.pumpAndSettle();
  }

  Entrega cadastrar() => store.cadastrarEntrega(
    tipo: TipoEntrega.farmacia,
    local: LocalDeRecebimento.portaria,
    estabelecimento: 'Drogaria',
  )!;

  group('Central da Portaria', () {
    testWidgets('abre pelo atalho do Início', (tester) async {
      await abrirApp(tester);

      await tester.tap(find.text('Portaria'));
      await tester.pumpAndSettle();

      expect(find.text('Central da Portaria'), findsOneWidget);
    });

    testWidgets('abre pela aba Mais', (tester) async {
      await abrirApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Mais'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Central da Portaria'));
      await tester.pumpAndSettle();

      expect(find.byType(TabBar), findsOneWidget);
    });

    testWidgets('navega entre as três abas e reutiliza as telas', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.portaria);
      expect(find.text('Suas entregas'), findsOneWidget);
      expect(find.text('Encomenda na portaria'), findsOneWidget);

      await abrirAba(tester, 'Visitantes');
      expect(find.text('Novo visitante'), findsOneWidget);

      await abrirAba(tester, 'Entregas');
      expect(find.text('Nova entrega'), findsOneWidget);
    });

    testWidgets('não cria sexta aba principal', (tester) async {
      await abrirApp(tester);

      expect(find.byType(NavigationDestination), findsNWidgets(5));
    });

    testWidgets('encomendas retiradas ficam no histórico', (tester) async {
      await abrirRota(tester, AppRoutes.encomendas);

      expect(find.text('Histórico'), findsOneWidget);
      expect(find.text('Pacote retirado'), findsOneWidget);
    });
  });

  group('Fluxo da Entrega Segura', () {
    testWidgets('cadastro mostra o código, a validade e o aviso', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.novaEntrega);

      await tester.enterText(find.byType(TextField).at(0), 'Mercadinho');
      await tester.enterText(find.byType(TextField).at(1), 'Tocar o interfone');
      await tester.tap(find.text('Cadastrar entrega'));
      await tester.pumpAndSettle();

      final entrega = store.entregas.single;
      expect(find.text(entrega.codigo.valor), findsOneWidget);
      expect(find.text('Válido até 30/10/2026 às 10:00'), findsOneWidget);
      expect(find.textContaining('não libera a entrada'), findsOneWidget);
      expect(find.text('Tocar o interfone'), findsOneWidget);
    });

    testWidgets('formulário só oferece os locais permitidos', (tester) async {
      await abrirApp(tester);
      store.regrasDeRecebimento = const RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.somentePortaria,
      );
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.novaEntrega,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Na portaria'));
      await tester.pumpAndSettle();

      expect(find.textContaining('mediante autorização, '), findsNothing);
      expect(find.textContaining('Na porta do apartamento'), findsNothing);
    });

    testWidgets('morador só vê simulação separada e identificada', (
      tester,
    ) async {
      await abrirApp(tester);
      final entrega = cadastrar();
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.entregaDetalhe,
        arguments: entrega.id,
      );
      await tester.pumpAndSettle();

      expect(find.text('Simulação de demonstração'), findsOneWidget);
      await tester.tap(find.text('Simular: Entregador chegou'));
      await tester.pumpAndSettle();

      expect(find.text('Entregador chegou (simulação)'), findsOneWidget);
      expect(find.text('Cancelar entrega'), findsNothing);
    });

    testWidgets('cancelar pede confirmação e invalida o código', (
      tester,
    ) async {
      await abrirApp(tester);
      final entrega = cadastrar();
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.entregaDetalhe,
        arguments: entrega.id,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancelar entrega'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar entrega').last);
      await tester.pumpAndSettle();

      expect(find.text('Cancelada'), findsOneWidget);
      expect(find.text('Código cancelado'), findsOneWidget);
    });

    testWidgets('expirada oferece novo código na tela', (tester) async {
      await abrirApp(tester);
      final entrega = cadastrar();
      final anterior = entrega.codigo.valor;
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.entregaDetalhe,
        arguments: entrega.id,
      );
      await tester.pumpAndSettle();

      store.relogio = () => inicio.add(const Duration(minutes: 61));
      store.atualizarHorario();
      await tester.pumpAndSettle();
      expect(find.text('Expirada'), findsOneWidget);

      await tester.tap(find.text('Gerar novo código'));
      await tester.pumpAndSettle();

      expect(find.text('Aguardando entrega'), findsOneWidget);
      expect(find.text(anterior), findsNothing);
      expect(find.text(entrega.codigo.valor), findsOneWidget);
    });

    testWidgets('lista separa aguardadas e histórico', (tester) async {
      await abrirApp(tester);
      cadastrar();
      store.cancelarEntrega(cadastrar());
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.portaria,
      );
      await tester.pumpAndSettle();

      await abrirAba(tester, 'Entregas');

      expect(find.text('Entregas aguardadas'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);
      expect(find.textContaining('Cancelada ·'), findsOneWidget);
    });
  });

  group('Alertas', () {
    bool sinoAtivo() => store.temAlertas;

    testWidgets('encomenda nova vira aguardando depois de vista', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.notificacoes);
      expect(find.text('Nova encomenda recebida'), findsOneWidget);

      await tester.tap(find.text('Nova encomenda recebida'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Nova encomenda recebida'), findsNothing);
      expect(find.text('Aguardando retirada'), findsOneWidget);
    });

    testWidgets('retirada gera um alerta que some ao ser visto', (
      tester,
    ) async {
      await abrirRota(tester, AppRoutes.notificacoes);
      store.marcarRetirada(store.encomendas.first);
      await tester.pumpAndSettle();

      expect(find.text('Encomenda retirada'), findsOneWidget);
      expect(find.textContaining('Pacote retirado'), findsNothing);

      await tester.tap(find.text('Encomenda retirada'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Encomenda retirada'), findsNothing);
    });

    testWidgets('simular encomenda aparece nos alertas', (tester) async {
      await abrirRota(tester, AppRoutes.encomendas);

      await tester.tap(find.text('Simular nova encomenda'));
      await tester.pumpAndSettle();

      expect(
        store.alertas.where((a) => a.detalhe == 'Encomenda de demonstração'),
        hasLength(1),
      );
    });

    test('cada estado da entrega gera um único alerta', () {
      fixarHorario(inicio);
      final entrega = cadastrar();
      List<Alerta> daEntrega() =>
          store.alertas.where((a) => a.itemId == entrega.id).toList();

      expect(daEntrega().single.titulo, 'Entrega cadastrada');
      expect(daEntrega().single.demonstrativo, isFalse);

      for (final (status, titulo) in [
        (StatusEntrega.entregadorChegou, 'Entregador chegou (demonstração)'),
        (
          StatusEntrega.recebidaNaPortaria,
          'Pedido recebido na portaria (demonstração)',
        ),
        (
          StatusEntrega.entregueAoMorador,
          'Pedido entregue ao morador (demonstração)',
        ),
      ]) {
        store.simularStatusDaPortaria(entrega, status);
        expect(daEntrega().single.titulo, titulo);
        expect(daEntrega().single.demonstrativo, isTrue);
      }
    });

    test('cancelada e expirada têm alerta próprio', () {
      fixarHorario(inicio);
      final cancelada = cadastrar();
      final expirada = cadastrar();
      store.cancelarEntrega(cancelada);

      fixarHorario(inicio.add(const Duration(minutes: 60)));

      String titulo(Entrega e) =>
          store.alertas.singleWhere((a) => a.itemId == e.id).titulo;
      expect(titulo(cancelada), 'Entrega cancelada');
      expect(titulo(expirada), 'Entrega expirada');
    });

    test('alerta visto não volta e o sino acompanha', () {
      fixarHorario(inicio);
      store.alternarPreferencia('Avisos', false);
      store.alternarPreferencia('Encomendas', false);
      store.alternarPreferencia('Financeiro', false);
      expect(sinoAtivo(), isFalse);

      final entrega = cadastrar();
      expect(sinoAtivo(), isTrue);

      store.marcarAlertaVisto(store.alertas.single);
      expect(sinoAtivo(), isFalse);

      store.simularStatusDaPortaria(entrega, StatusEntrega.entregadorChegou);
      expect(sinoAtivo(), isTrue);
    });

    test('novo código recria o alerta da entrega', () {
      fixarHorario(inicio);
      store.alternarPreferencia('Encomendas', false);
      final entrega = cadastrar();
      store.marcarAlertaVisto(
        store.alertas.singleWhere((a) => a.itemId == entrega.id),
      );

      fixarHorario(inicio.add(const Duration(minutes: 61)));
      store.renovarCodigo(entrega);

      expect(store.alertas.where((a) => a.itemId == entrega.id), hasLength(1));
    });

    test('preferência de entregas desliga esses alertas', () {
      fixarHorario(inicio);
      cadastrar();

      store.alternarPreferencia('Entregas', false);

      expect(store.alertas.any((a) => a.tipo == TipoAlerta.entrega), isFalse);
    });

    testWidgets('alerta abre a entrega', (tester) async {
      await abrirApp(tester);
      cadastrar();
      Navigator.pushNamed(
        tester.element(find.byType(NavigationBar)),
        AppRoutes.notificacoes,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Entrega cadastrada'));
      await tester.pumpAndSettle();

      expect(find.text('Código de identificação'), findsOneWidget);
    });
  });

  group('Responsividade', () {
    for (final largura in [320.0, 360.0, 412.0]) {
      final tela = Size(largura, 640);

      testWidgets('Central e formulário em $largura px', (tester) async {
        await abrirRota(tester, AppRoutes.portaria, tela: tela);
        await abrirAba(tester, 'Visitantes');
        await abrirAba(tester, 'Entregas');
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Nova entrega'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // A tela pequena precisa rolar até o botão.
        await tester.scrollUntilVisible(
          find.text('Cadastrar entrega'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Cadastrar entrega'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('cabeçalho, painel e perfil em $largura px', (tester) async {
        await abrirApp(tester, tela: tela);
        store.atualizarPerfil('Maria Eduarda Albuquerque Figueiredo', '', '');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Jardim das Oliveiras'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await tester.tap(find.text('MF'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Salvar alterações'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Salvar alterações'), findsOneWidget);
      });
    }
  });
}
