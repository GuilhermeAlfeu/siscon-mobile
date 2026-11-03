import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

Future<void> _abrirApp(WidgetTester tester) async {
  await tester.pumpWidget(const SisconApp());
  await tester.pumpAndSettle();
}

Future<void> _tocarAba(WidgetTester tester, String aba) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(aba)),
  );
  await tester.pumpAndSettle();
}

void main() {
  carregarDadosAntesDeCadaTeste();

  final store = AppStore.instance;

  group('Localização', () {
    testWidgets('seletores em português e horário em 24 horas', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);
      final context = tester.element(find.text('No seu condomínio'));

      final material = MaterialLocalizations.of(context);
      expect(Localizations.localeOf(context), const Locale('pt', 'BR'));
      expect(material.okButtonLabel, 'OK');
      expect(material.cancelButtonLabel, 'Cancelar');
      expect(const TimeOfDay(hour: 14, minute: 5).format(context), '14:05');
      expect(material.formatCompactDate(DateTime(2026, 3, 5)), '05/03/2026');
    });
  });

  group('Fluxo de reserva', () {
    Future<void> escolherHoje12As14(WidgetTester tester) async {
      await _abrirApp(tester);
      await _tocarAba(tester, 'Reservas');
      await tester.tap(find.text('Consultar datas ›').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Relógio de 24 horas: sem seletor de AM/PM.
      expect(find.text('AM'), findsNothing);
      expect(find.text('PM'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    testWidgets('confirma com data e hora em pt-BR', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));

      await escolherHoje12As14(tester);

      expect(
        find.textContaining('30/10/2026 · 12:00 às 14:00'),
        findsOneWidget,
      );
    });

    testWidgets('recusa horário que já passou', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 13));

      await escolherHoje12As14(tester);

      expect(
        find.text('Escolha uma data e um horário futuros.'),
        findsOneWidget,
      );
      expect(find.text('Solicitar reserva'), findsNothing);
    });
  });

  group('Início', () {
    testWidgets('sem reservas não mostra exemplo vencido', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      expect(find.text('Nenhuma reserva agendada'), findsOneWidget);
      expect(find.textContaining('Exemplo'), findsNothing);
    });

    testWidgets('mostra a mesma próxima reserva da aba Reservas', (
      tester,
    ) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      store.adicionarReserva(reserva('Quadra', DateTime(2026, 11, 2), 18, 19));
      store.adicionarReserva(
        reserva('Churrasqueira', DateTime(2026, 11, 2), 14, 16),
      );
      await tester.pumpAndSettle();

      expect(find.text('NOV'), findsOneWidget);
      expect(find.text('02'), findsOneWidget);
      expect(find.text('02/11 · 14:00 às 16:00'), findsOneWidget);

      await _tocarAba(tester, 'Reservas');
      expect(find.text('14:00 às 16:00'), findsOneWidget);
    });

    testWidgets('ajusta os indicadores depois das datas', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 11, 8, 9));
      await _abrirApp(tester);

      expect(find.text('Vencida'), findsOneWidget);
      expect(find.text('Vencida há 3 dias'), findsOneWidget);
    });

    testWidgets('conta os dias reais até o vencimento', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      expect(find.text('Faltam 6 dias para o vencimento'), findsOneWidget);
      expect(find.text('Vence em 05 nov'), findsOneWidget);
    });
  });

  group('Avisos', () {
    testWidgets('separa os encerrados e não conta como novos', (tester) async {
      usarTela(tester, const Size(412, 1800));
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);
      await _tocarAba(tester, 'Avisos');

      expect(find.text('Encerrados'), findsOneWidget);
      expect(find.text('Não lidos · 0'), findsOneWidget);
      expect(find.text('1 novo'), findsNothing);
      expect(find.text('Outubro 2026'), findsOneWidget);
    });

    testWidgets('mostra novo enquanto o evento não passou', (tester) async {
      usarTela(tester, const Size(412, 1800));
      fixarHorario(DateTime(2026, 10, 27, 9));
      await _abrirApp(tester);
      await _tocarAba(tester, 'Avisos');

      expect(find.text('Encerrados'), findsNothing);
      expect(find.text('1 novo'), findsOneWidget);
    });
  });

  group('Cabeçalho', () {
    testWidgets('reflete o perfil salvo', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 15));
      await _abrirApp(tester);
      expect(find.text('Boa tarde, Ana.'), findsOneWidget);
      expect(find.text('AC'), findsOneWidget);

      await _tocarAba(tester, 'Mais');
      await tester.tap(find.text('Ana'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Beatriz Lima');
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Beatriz Lima'), findsOneWidget);
      expect(find.text('BL'), findsOneWidget);

      await _tocarAba(tester, 'Início');
      expect(find.text('Boa tarde, Beatriz.'), findsOneWidget);
    });

    testWidgets('saudação acompanha o horário ao voltar para o app', (
      tester,
    ) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 11));
      await _abrirApp(tester);
      expect(find.text('Bom dia, Ana.'), findsOneWidget);

      store.relogio = () => DateTime(2026, 10, 30, 19);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Boa noite, Ana.'), findsOneWidget);
    });
  });

  group('Navegação', () {
    testWidgets('atalho Solicitações abre Manutenção', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      await tester.tap(find.text('Solicitações'));
      await tester.pumpAndSettle();

      expect(find.text('Nova solicitação'), findsOneWidget);
      expect(find.textContaining('Em atendimento'), findsOneWidget);
    });

    testWidgets('atalho Portaria leva a Encomendas e Visitantes', (
      tester,
    ) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      await tester.tap(find.text('Portaria'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encomendas').last);
      await tester.pumpAndSettle();
      expect(find.text('Suas entregas'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Portaria'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Visitantes').last);
      await tester.pumpAndSettle();
      expect(find.text('Novo visitante'), findsOneWidget);
    });

    testWidgets('sino abre Notificações', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);

      await tester.tap(find.byIcon(Icons.notifications_none));
      await tester.pumpAndSettle();

      expect(find.text('Preferências de alertas'), findsOneWidget);
    });

    testWidgets('voltar retorna ao Início e só então sai', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);
      await _tocarAba(tester, 'Reservas');
      expect(find.text('Bom dia, Ana.'), findsNothing);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Bom dia, Ana.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      expect(await tester.binding.handlePopRoute(), isFalse);
    });

    testWidgets('voltar em subpágina fecha só a subpágina', (tester) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await _abrirApp(tester);
      await _tocarAba(tester, 'Mais');
      await tester.tap(find.text('Encomendas'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Serviços do condomínio'), findsOneWidget);
    });
  });

  group('Responsividade', () {
    const abas = ['Início', 'Avisos', 'Finanças', 'Reservas', 'Mais'];

    for (final largura in [320.0, 360.0, 412.0]) {
      testWidgets('cinco abas sem overflow em $largura px', (tester) async {
        usarTela(tester, Size(largura, 2400));
        fixarHorario(DateTime(2026, 10, 30, 9));
        store.adicionarReserva(reserva('Quadra', DateTime(2026, 11, 2), 8, 9));
        await _abrirApp(tester);

        for (final aba in abas) {
          await _tocarAba(tester, aba);
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('Início com fonte ampliada em 320 px', (tester) async {
      usarTela(tester, const Size(320, 2400));
      fixarHorario(DateTime(2026, 10, 30, 9));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _abrirApp(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Minhas reservas rola com lista longa', (tester) async {
      usarTela(tester, const Size(320, 640));
      fixarHorario(DateTime(2026, 10, 30, 9));
      for (var dia = 1; dia <= 20; dia++) {
        store.adicionarReserva(
          reserva('Quadra', DateTime(2026, 11, dia), 8, 9),
        );
      }
      await _abrirApp(tester);
      await _tocarAba(tester, 'Reservas');

      await tester.tap(find.text('Minhas reservas'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
