import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/mock/mock_data.dart';
import 'package:siscon_mobile/data/repositories/siscon_repository.dart';

import 'helpers.dart';

class _RepositorioDeTeste implements SisconRepository {
  @override
  Future<Usuario> buscarUsuario() async => const Usuario(
    nome: 'Carla Dias',
    iniciais: 'CD',
    unidades: [
      Unidade(condominio: 'Outro', bloco: 'Bloco 1', apartamento: 'Casa 1'),
    ],
  );

  @override
  Future<List<Entrega>> buscarEntregas() async => [];

  @override
  Future<List<Contato>> buscarContatos() async => [];

  @override
  Future<List<Lancamento>> buscarLancamentos() async => [];

  @override
  Future<RegrasDeRecebimento> buscarRegrasDeRecebimento() async =>
      const RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.somentePortaria,
      );

  @override
  Future<List<Aviso>> buscarAvisos() async => [];

  @override
  Future<List<Cobranca>> buscarCobrancasEmAberto() async => [];

  @override
  Future<List<Pagamento>> buscarPagamentos() async => [];

  @override
  Future<List<Espaco>> buscarEspacos() async => [];

  @override
  Future<List<Reserva>> buscarReservas() async => [];

  @override
  Future<List<Encomenda>> buscarEncomendas() async => [];

  @override
  Future<List<Visitante>> buscarVisitantes() async => [];

  @override
  Future<List<Solicitacao>> buscarSolicitacoes() async => [];

  @override
  Future<List<Mensagem>> buscarMensagens() async => [];

  @override
  Future<Map<String, bool>> buscarPreferencias() async => {};
}

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  group('Repositório', () {
    testWidgets('app funciona com outra implementação e sem dados', (
      tester,
    ) async {
      usarTela(tester, telaAlta);
      fixarHorario(DateTime(2026, 10, 30, 9));
      await tester.runAsync(() => store.carregar(_RepositorioDeTeste()));

      await tester.pumpWidget(const SisconApp());
      await tester.pumpAndSettle();

      expect(find.text('Bom dia, Carla.'), findsOneWidget);
      expect(find.text('CD'), findsOneWidget);
      expect(find.text('Vence em 05 nov'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('recarregar descarta o estado anterior', () async {
      fixarHorario(DateTime(2026, 10, 30, 9));
      store.adicionarReserva(reserva('Quadra', DateTime(2026, 11, 2), 8, 9));

      await store.carregar(_RepositorioDeTeste());
      expect(store.reservas, isEmpty);
    });
  });

  group('Modelos', () {
    test('total da cobrança é a soma dos itens', () {
      expect(MockData.cobrancasEmAberto.first.valorCentavos, 68500);
    });

    test('espaço aceita só intervalos no horário de funcionamento', () {
      const espaco = Espaco(
        tipo: TipoEspaco.quadra,
        nome: 'Quadra',
        descricao: '',
        horaAbertura: 8,
        horaFechamento: 22,
      );
      TimeOfDay hora(int h, [int m = 0]) => TimeOfDay(hour: h, minute: m);

      expect(espaco.horario, 'Das 8h às 22h');
      expect(espaco.aceitaIntervalo(hora(8), hora(22)), isTrue);
      expect(espaco.aceitaIntervalo(hora(7, 59), hora(9)), isFalse);
      expect(espaco.aceitaIntervalo(hora(21), hora(22, 1)), isFalse);
      expect(espaco.aceitaIntervalo(hora(10), hora(10)), isFalse);
    });

    test('moeda em pt-BR', () {
      expect(formatarMoeda(68500), 'R\$ 685,00');
      expect(formatarMoeda(67250), 'R\$ 672,50');
      expect(formatarMoeda(5), 'R\$ 0,05');
      expect(formatarMoeda(168500), 'R\$ 1.685,00');
      expect(formatarMoeda(123456789), 'R\$ 1.234.567,89');
    });
  });

  group('Rotas', () {
    const rotas = {
      AppRoutes.perfil: 'Meu perfil',
      AppRoutes.encomendas: 'Encomendas',
      AppRoutes.visitantes: 'Visitantes',
      AppRoutes.manutencao: 'Manutenção',
      AppRoutes.mensagens: 'Administração',
      AppRoutes.documentos: 'Documentos',
      AppRoutes.notificacoes: 'Notificações',
      AppRoutes.configuracoes: 'Configurações',
      AppRoutes.ajuda: 'Ajuda e suporte',
    };

    for (final MapEntry(key: rota, value: titulo) in rotas.entries) {
      testWidgets('$rota abre "$titulo" e volta para o shell', (tester) async {
        usarTela(tester, telaAlta);
        await tester.pumpWidget(const SisconApp());
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(NavigationBar));

        Navigator.pushNamed(context, rota);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: find.byType(AppBar), matching: find.text(titulo)),
          findsOneWidget,
        );

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
      });
    }

    testWidgets('Configurações empilha e volta passo a passo', (tester) async {
      usarTela(tester, telaAlta);
      await tester.pumpWidget(const SisconApp());
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(NavigationBar));

      Navigator.pushNamed(context, AppRoutes.configuracoes);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dados cadastrais'));
      await tester.pumpAndSettle();
      expect(find.text('Meu perfil'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Dados cadastrais'), findsOneWidget);
    });
  });
}
