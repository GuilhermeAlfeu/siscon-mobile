import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  const codigo = 'AB12-99';
  final inicio = DateTime(2026, 10, 30, 9);

  Future<void> abrirApp(WidgetTester tester, {Size tela = telaAlta}) async {
    usarTela(tester, tela);
    fixarHorario(inicio);
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> irPara(
    WidgetTester tester,
    String rota, {
    Object? argumento,
  }) async {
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

  Entrega registrar() => store.registrarEntrega(
    tipo: TipoEntrega.comida,
    codigo: codigo,
    observacao: 'Tocar o interfone',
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
      await abrirApp(tester);
      await irPara(tester, AppRoutes.portaria);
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
      await abrirApp(tester);
      await irPara(tester, AppRoutes.encomendas);

      expect(find.text('Histórico'), findsOneWidget);
      expect(find.text('Pacote retirado'), findsOneWidget);
    });
  });

  group('Registro de entrega', () {
    testWidgets('formulário não pede local nem unidade', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.novaEntrega);

      expect(find.text('Local de recebimento'), findsNothing);
      expect(
        find.text('Jardim das Oliveiras · Bloco B · Apto 204'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(3));
    });

    testWidgets('oferece comida, mercado, farmácia e outros', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.novaEntrega);

      await tester.tap(find.text('Comida'));
      await tester.pumpAndSettle();

      for (final tipo in TipoEntrega.values) {
        expect(find.text(tipo.rotulo), findsWidgets);
      }
      await tester.tap(find.text('Farmácia').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(store.entregas.single.tipo, TipoEntrega.farmacia);
    });

    testWidgets('registrar volta à lista como Aguardando, sem o código', (
      tester,
    ) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.portaria);
      await abrirAba(tester, 'Entregas');
      await tester.tap(find.text('Nova entrega'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(1), codigo);
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(find.text('Aguardando'), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);
      expect(find.textContaining(codigo), findsNothing);
      expect(store.entregas.single.temCodigo, isTrue);
    });

    testWidgets('campo de código aceita letras e números', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.novaEntrega);

      await tester.enterText(find.byType(TextField).at(1), 'Ab 12!');
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(store.entregas.single.codigoPara(PerfilDeAcesso.morador), 'Ab12');
    });

    testWidgets('lista separa aguardando e histórico', (tester) async {
      await abrirApp(tester);
      registrar();
      store.cancelarEntrega(registrar());
      await irPara(tester, AppRoutes.portaria);

      await abrirAba(tester, 'Entregas');

      expect(find.text('Aguardando'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);
      expect(find.textContaining('Cancelada ·'), findsOneWidget);
    });
  });

  group('Detalhe da entrega', () {
    Future<Entrega> abrirDetalhe(WidgetTester tester) async {
      await abrirApp(tester);
      final entrega = registrar();
      await irPara(tester, AppRoutes.entregaDetalhe, argumento: entrega.id);
      return entrega;
    }

    testWidgets('código fica oculto até uma ação explícita', (tester) async {
      await abrirDetalhe(tester);
      expect(find.text(codigo), findsNothing);
      expect(find.text('••••••'), findsOneWidget);

      await tester.tap(find.text('Mostrar código'));
      await tester.pumpAndSettle();
      expect(find.text(codigo), findsOneWidget);

      await tester.tap(find.text('Ocultar código'));
      await tester.pumpAndSettle();
      expect(find.text(codigo), findsNothing);
    });

    testWidgets('mostrar o código não muda o status', (tester) async {
      final entrega = await abrirDetalhe(tester);

      await tester.tap(find.text('Mostrar código'));
      await tester.pumpAndSettle();

      expect(entrega.status, StatusEntrega.aguardando);
    });

    testWidgets('não existe ação para confirmar o recebimento', (tester) async {
      await abrirDetalhe(tester);

      expect(find.textContaining('Simular'), findsNothing);
      expect(find.textContaining('Confirmar'), findsNothing);
      expect(find.text('Simulação de demonstração'), findsNothing);
    });

    testWidgets('remover código pede confirmação e mantém o registro', (
      tester,
    ) async {
      final entrega = await abrirDetalhe(tester);

      await tester.tap(find.text('Remover código'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(entrega.temCodigo, isFalse);
      expect(find.text('Código do aplicativo'), findsNothing);
      expect(find.text('Aguardando'), findsOneWidget);
    });

    testWidgets('cancelar pede confirmação e atualiza o status', (
      tester,
    ) async {
      await abrirDetalhe(tester);

      await tester.tap(find.text('Cancelar entrega'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar entrega').last);
      await tester.pumpAndSettle();

      expect(find.text('Cancelada'), findsOneWidget);
      expect(find.text('Cancelar entrega'), findsNothing);
      expect(find.text('Código do aplicativo'), findsNothing);
    });

    testWidgets('id inexistente mostra item não encontrado', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.entregaDetalhe, argumento: 'inexistente');

      expect(find.text('Item não encontrado.'), findsOneWidget);
    });
  });

  group('Alertas', () {
    testWidgets('encomenda nova vira aguardando depois de vista', (
      tester,
    ) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.notificacoes);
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
      await abrirApp(tester);
      await irPara(tester, AppRoutes.notificacoes);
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

    testWidgets('encomenda registrada pela portaria aparece nos alertas', (
      tester,
    ) async {
      await abrirApp(tester);
      store.escolherPerfil(PerfilDeAcesso.portaria);
      await irPara(tester, AppRoutes.encomendas);

      await tester.tap(find.text('Registrar encomenda'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Caixa da farmácia');
      await tester.tap(find.text('Registrar'));
      await tester.pumpAndSettle();

      expect(
        store.alertas.where((a) => a.detalhe == 'Caixa da farmácia'),
        hasLength(1),
      );
    });

    testWidgets('morador não vê o registro de encomendas', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.encomendas);

      expect(find.text('Registrar encomenda'), findsNothing);
    });

    testWidgets('alerta abre a entrega e não mostra o código', (tester) async {
      await abrirApp(tester);
      registrar();
      await irPara(tester, AppRoutes.notificacoes);
      expect(find.textContaining(codigo), findsNothing);

      await tester.tap(find.text('Entrega cadastrada'));
      await tester.pumpAndSettle();

      expect(find.text('Código do aplicativo'), findsOneWidget);
      expect(find.text(codigo), findsNothing);
    });
  });

  group('Responsividade', () {
    for (final largura in [320.0, 360.0, 412.0]) {
      final tela = Size(largura, 640);

      testWidgets('Central e formulário em $largura px', (tester) async {
        await abrirApp(tester, tela: tela);
        await irPara(tester, AppRoutes.portaria);
        await abrirAba(tester, 'Visitantes');
        await abrirAba(tester, 'Entregas');
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Nova entrega'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // A tela pequena precisa rolar até o botão.
        await tester.scrollUntilVisible(
          find.text('Registrar entrega'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Registrar entrega'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('detalhe da entrega em $largura px', (tester) async {
        await abrirApp(tester, tela: tela);
        final entrega = registrar();
        await irPara(tester, AppRoutes.entregaDetalhe, argumento: entrega.id);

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
