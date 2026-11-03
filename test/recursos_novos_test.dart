import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/services/discador.dart';
import 'package:siscon_mobile/core/services/estado_local_storage.dart';
import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';
import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/repositories/mock_siscon_repository.dart';

import 'helpers.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _SeletorFalso implements SeletorDeImagem {
  @override
  Future<Uint8List?> selecionarDaGaleria() async => _png;
}

class _DiscadorFalso implements Discador {
  _DiscadorFalso({this.consegue = true});

  final bool consegue;
  final numeros = <String>[];

  @override
  Future<bool> ligar(String telefone) async {
    numeros.add(telefone);
    return consegue;
  }
}

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();
  setUp(() => Servicos.seletorDeImagem = _SeletorFalso());
  tearDown(() => CorTematica.escuro = false);

  final inicio = DateTime(2026, 10, 30, 9);

  Future<void> abrirApp(WidgetTester tester, {Size tela = telaAlta}) async {
    usarTela(tester, tela);
    fixarHorario(inicio);
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> irPara(WidgetTester tester, String rota, {Object? id}) async {
    Navigator.pushNamed(
      tester.element(find.byType(NavigationBar)),
      rota,
      arguments: id,
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrirAba(WidgetTester tester, String aba) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(aba)),
    );
    await tester.pumpAndSettle();
  }

  group('Persistência local', () {
    test('restaura o que foi feito depois de reiniciar o app', () async {
      fixarHorario(inicio);
      store.persistenciaAtiva = true;
      store.adicionarReserva(reserva('Quadra', DateTime(2026, 11, 2), 8, 9));
      store.marcarRetirada(store.encomendas.first);
      store.registrarEntrega(tipo: TipoEntrega.comida, codigo: 'AB12');
      store.registrarAchado(nome: 'Chave', descricao: 'No hall', foto: _png);
      store.atualizarPerfil('Beatriz Lima', '1199', 'b@exemplo.com');
      store.alternarPreferencia('Avisos', false);
      store.alternarModoEscuro(true);
      store.escolherPerfil(PerfilDeAcesso.sindico);
      store.publicarAviso(
        categoria: CategoriaAviso.reuniao,
        titulo: 'Reunião extra',
        data: DateTime(2026, 11, 10),
        horario: 'Às 20h',
        descricao: 'Pauta da obra.',
        local: 'Salão',
      );
      await store.aguardarSalvamento();

      store.persistenciaAtiva = false;
      await store.carregar(MockSisconRepository());
      expect(store.reservas, isEmpty);
      await store.restaurarEstadoSalvo();

      expect(store.reservas.single.espaco, 'Quadra');
      expect(store.reservas.single.inicio, const TimeOfDay(hour: 8, minute: 0));
      expect(store.encomendas.first.status, StatusEncomenda.retirada);
      expect(store.entregas.single.codigoPara(PerfilDeAcesso.morador), 'AB12');
      expect(store.achados.single.foto, _png);
      expect(store.nome, 'Beatriz Lima');
      expect(store.iniciais, 'BL');
      expect(store.email, 'b@exemplo.com');
      expect(store.preferencias['Avisos'], isFalse);
      expect(store.modoEscuro, isTrue);
      expect(store.perfilAtivo, PerfilDeAcesso.sindico);
      expect(
        store.avisos.where((a) => a.titulo == 'Reunião extra'),
        hasLength(1),
      );
      expect(store.avisos, hasLength(4));
    });

    test('estado ilegível é ignorado sem aplicar nada pela metade', () async {
      (Servicos.estadoLocal as EstadoEmMemoria).salvo = {
        'nome': 'Outra pessoa',
        'perfil': 'inexistente',
      };

      await store.restaurarEstadoSalvo();

      expect(store.nome, 'Ana');
      expect(store.perfilAtivo, PerfilDeAcesso.morador);
      expect(store.persistenciaAtiva, isTrue);
    });

    test('arquivo local grava, relê e trata conteúdo inválido', () async {
      final pasta = Directory.systemTemp.createTempSync('siscon_estado');
      addTearDown(() => pasta.deleteSync(recursive: true));
      final arquivo = EstadoLocalEmArquivo(diretorioBase: () async => pasta);

      expect(await arquivo.carregar(), isNull);
      await arquivo.salvar({'versao': 1});
      expect(await arquivo.carregar(), {'versao': 1});

      File('${pasta.path}${Platform.pathSeparator}estado.json')
          .writeAsStringSync('{não é json');
      expect(await arquivo.carregar(), isNull);
    });

    test('sem persistência ativa nada é gravado', () async {
      fixarHorario(inicio);
      store.adicionarReserva(reserva('Quadra', DateTime(2026, 11, 2), 8, 9));
      await store.aguardarSalvamento();

      expect((Servicos.estadoLocal as EstadoEmMemoria).salvo, isNull);
    });
  });

  group('Perfis e permissões', () {
    test('morador só lê o que é da administração e da portaria', () {
      fixarHorario(inicio);
      final achado = store.registrarAchado(
        nome: 'Guarda-chuva',
        descricao: 'Azul',
      );
      final entrega = store.registrarEntrega(tipo: TipoEntrega.mercado)!;

      expect(
        store.publicarAviso(
          categoria: CategoriaAviso.reuniao,
          titulo: 'x',
          data: inicio,
          horario: '',
          descricao: 'x',
          local: 'x',
        ),
        isNull,
      );
      expect(store.registrarEncomenda('Caixa'), isFalse);
      expect(store.adicionarContato(nome: 'x', telefone: '1'), isFalse);
      expect(store.removerContato(store.contatos.first), isFalse);
      expect(
        store.adicionarLancamento(
          descricao: 'x',
          tipo: TipoLancamento.despesa,
          valorCentavos: 100,
          mes: inicio,
        ),
        isFalse,
      );
      expect(store.marcarAchadoDevolvido(achado), isFalse);
      expect(store.confirmarRecebimento(entrega), isFalse);
      expect(
        store.atualizarSolicitacao(
          store.solicitacoes.first,
          StatusSolicitacao.concluida,
        ),
        isFalse,
      );
    });

    test('portaria publica como PORTARIA e confirma entregas', () {
      fixarHorario(inicio);
      final entrega = store.registrarEntrega(
        tipo: TipoEntrega.comida,
        codigo: 'XY99',
      )!;
      store.escolherPerfil(PerfilDeAcesso.portaria);

      final aviso = store.publicarAviso(
        categoria: CategoriaAviso.reuniao,
        titulo: 'Elevador parado',
        data: inicio,
        horario: '',
        descricao: 'Manutenção hoje.',
        local: 'Bloco B',
      )!;
      expect(aviso.origem, 'PORTARIA');
      expect(aviso.categoria, CategoriaAviso.portaria);

      expect(entrega.codigoPara(store.perfilAtivo), 'XY99');
      expect(store.cancelarEntrega(entrega), isFalse);
      expect(store.confirmarRecebimento(entrega), isTrue);
      expect(entrega.status, StatusEntrega.recebida);
      expect(entrega.temCodigo, isFalse);
      expect(
        store.alertas.any((a) => a.titulo == 'Entrega recebida pela portaria'),
        isTrue,
      );
      expect(store.adicionarContato(nome: 'x', telefone: '1'), isFalse);
    });

    test('síndico publica como ADMINISTRAÇÃO e cuida das contas', () {
      fixarHorario(inicio);
      store.escolherPerfil(PerfilDeAcesso.sindico);

      final aviso = store.publicarAviso(
        categoria: CategoriaAviso.areasComuns,
        titulo: 'Piscina',
        data: inicio,
        horario: '',
        descricao: 'Fechada.',
        local: 'Piscina',
      )!;
      expect(aviso.origem, 'ADMINISTRAÇÃO');
      expect(aviso.categoria, CategoriaAviso.areasComuns);
      expect(store.excluirAviso(aviso), isTrue);
      expect(store.excluirAviso(store.avisos.first), isFalse);

      expect(store.adicionarContato(nome: 'Zelador', telefone: '123'), isTrue);
      expect(
        store.adicionarLancamento(
          descricao: 'Pintura',
          tipo: TipoLancamento.despesa,
          valorCentavos: 50000,
          mes: DateTime(2026, 10, 20),
        ),
        isTrue,
      );
      expect(
        store.totalDe(DateTime(2026, 10), TipoLancamento.despesa),
        3130000,
      );
      expect(store.registrarEncomenda('Caixa'), isFalse);

      final solicitacao = store.solicitacoes.first;
      expect(
        store.atualizarSolicitacao(solicitacao, StatusSolicitacao.concluida),
        isTrue,
      );
      expect(solicitacao.historico.last.descricao, contains('Concluída'));
    });

    testWidgets('perfil é trocado em Mais e muda as ações disponíveis', (
      tester,
    ) async {
      await abrirApp(tester);
      await abrirAba(tester, 'Avisos');
      expect(find.text('Novo aviso'), findsNothing);

      await abrirAba(tester, 'Mais');
      final chip = find.widgetWithText(ChoiceChip, 'Portaria');
      await tester.scrollUntilVisible(
        chip,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(store.perfilAtivo, PerfilDeAcesso.portaria);
      expect(find.textContaining('não é controle de acesso'), findsOneWidget);

      await abrirAba(tester, 'Avisos');
      expect(find.text('Novo aviso'), findsOneWidget);
    });
  });

  group('Avisos', () {
    testWidgets('busca por texto e filtra por categoria', (tester) async {
      await abrirApp(tester);
      await abrirAba(tester, 'Avisos');

      await tester.enterText(find.byType(TextField), 'jardins');
      await tester.pumpAndSettle();
      expect(find.text('Cuidado com os jardins'), findsOneWidget);
      expect(find.text('Assembleia de moradores'), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text('REUNIÃO').first);
      await tester.pumpAndSettle();
      expect(find.text('Assembleia de moradores'), findsOneWidget);
      expect(find.text('Cuidado com os jardins'), findsNothing);

      await tester.enterText(find.byType(TextField), 'piscina');
      await tester.pumpAndSettle();
      expect(find.text('Nenhum aviso encontrado.'), findsOneWidget);
    });

    testWidgets('portaria publica um aviso pelo formulário', (tester) async {
      await abrirApp(tester);
      store.escolherPerfil(PerfilDeAcesso.portaria);
      await irPara(tester, AppRoutes.novoAviso);

      await tester.enterText(find.byType(TextField).at(0), 'Elevador parado');
      await tester.enterText(find.byType(TextField).at(2), 'Bloco B');
      await tester.enterText(find.byType(TextField).at(3), 'Em manutenção.');
      await tester.tap(find.text('Publicar aviso'));
      await tester.pumpAndSettle();

      final aviso = store.avisos.last;
      expect(aviso.titulo, 'Elevador parado');
      expect(aviso.origem, 'PORTARIA');
      expect(store.avisoNaoLido(aviso), isTrue);
    });
  });

  group('Foto na solicitação', () {
    testWidgets('anexa a foto e mostra no detalhe', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.manutencao);
      await tester.tap(find.text('Nova solicitação'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Garagem');
      await tester.enterText(find.byType(TextField).at(1), 'Lâmpada');
      await tester.enterText(find.byType(TextField).at(2), 'Queimada');

      await tester.tap(find.text('Adicionar foto'));
      await tester.pumpAndSettle();
      expect(find.text('Trocar foto'), findsOneWidget);
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(store.solicitacoes.last.foto, _png);
      await tester.tap(find.text('Lâmpada'));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('Contatos úteis', () {
    testWidgets('tocar liga para o número', (tester) async {
      final discador = _DiscadorFalso();
      Servicos.discador = discador;
      await abrirApp(tester);
      await irPara(tester, AppRoutes.contatos);

      await tester.tap(find.text('SAMU'));
      await tester.pumpAndSettle();

      expect(discador.numeros, ['192']);
    });

    testWidgets('avisa quando não consegue ligar', (tester) async {
      Servicos.discador = _DiscadorFalso(consegue: false);
      await abrirApp(tester);
      await irPara(tester, AppRoutes.contatos);

      await tester.tap(find.text('Portaria'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível abrir o telefone.'), findsOneWidget);
    });

    testWidgets('só o síndico adiciona contatos', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.contatos);
      expect(find.text('Novo contato'), findsNothing);

      store.escolherPerfil(PerfilDeAcesso.sindico);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Novo contato'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Zelador');
      await tester.enterText(find.byType(TextField).at(1), '(00) 1234-5678');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Zelador'), findsOneWidget);
    });
  });

  group('Achados e perdidos', () {
    testWidgets('morador registra com nome, descrição e foto', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.achados);
      await tester.tap(find.text('Registrar item'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Chave de carro');
      await tester.enterText(find.byType(TextField).at(1), 'Perto do portão');
      await tester.tap(find.text('Adicionar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Registrar item'));
      await tester.pumpAndSettle();

      expect(find.text('Chave de carro'), findsOneWidget);
      expect(find.text('Disponível'), findsOneWidget);
      expect(find.text('Marcar como devolvido'), findsNothing);
      expect(store.achados.single.foto, _png);
    });

    testWidgets('portaria marca como devolvido', (tester) async {
      await abrirApp(tester);
      fixarHorario(inicio);
      store
        ..registrarAchado(nome: 'Óculos', descricao: 'No salão')
        ..escolherPerfil(PerfilDeAcesso.portaria);
      await irPara(tester, AppRoutes.achados);

      await tester.tap(find.text('Marcar como devolvido'));
      await tester.pumpAndSettle();

      expect(find.text('Devolvido'), findsOneWidget);
    });
  });

  group('Prestação de contas', () {
    testWidgets('mostra resumo do mês e troca de mês', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.prestacaoContas);

      expect(find.text('R\$ 41.100,00'), findsWidgets);
      expect(find.text('R\$ 30.800,00'), findsOneWidget);
      expect(find.text('R\$ 10.300,00'), findsOneWidget);

      await tester.tap(find.text('Setembro 2026'));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 40.350,00'), findsWidgets);
    });

    testWidgets('síndico adiciona lançamento pelo formulário', (tester) async {
      await abrirApp(tester);
      store.escolherPerfil(PerfilDeAcesso.sindico);
      await irPara(tester, AppRoutes.prestacaoContas);

      await tester.tap(find.text('Novo lançamento'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Pintura');
      await tester.enterText(find.byType(TextField).at(1), '1.250,50');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Pintura'), findsOneWidget);
      expect(find.text('R\$ 1.250,50'), findsOneWidget);
    });

    testWidgets('é acessível por Finanças', (tester) async {
      await abrirApp(tester);
      await abrirAba(tester, 'Finanças');

      await tester.tap(find.text('Prestação de contas'));
      await tester.pumpAndSettle();

      expect(find.text('Lançamentos'), findsOneWidget);
    });

    test('lê valores em reais', () {
      expect(centavosDeTexto('1.250,50'), 125050);
      expect(centavosDeTexto('99'), 9900);
      expect(centavosDeTexto('0,5'), 50);
      expect(centavosDeTexto('abc'), isNull);
    });
  });

  group('Modo escuro', () {
    testWidgets('troca as cores e volta ao claro', (tester) async {
      await abrirApp(tester);
      await irPara(tester, AppRoutes.configuracoes);

      await tester.tap(find.text('Modo escuro'));
      await tester.pumpAndSettle();

      expect(store.modoEscuro, isTrue);
      expect(CorTematica.escuro, isTrue);
      expect(AppColors.surface.toARGB32(), 0xFF182238);
      final tema = Theme.of(tester.element(find.byType(NavigationBar)));
      expect(tema.brightness, Brightness.dark);

      store.alternarModoEscuro(false);
      await tester.pumpAndSettle();
      expect(AppColors.surface.toARGB32(), 0xFFFFFFFF);
    });

    testWidgets('telas principais sem erro no modo escuro', (tester) async {
      store.alternarModoEscuro(true);
      await abrirApp(tester, tela: const Size(360, 2000));

      for (final aba in ['Início', 'Avisos', 'Finanças', 'Reservas', 'Mais']) {
        await abrirAba(tester, aba);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Responsividade dos novos recursos', () {
    const rotas = [
      AppRoutes.contatos,
      AppRoutes.achados,
      AppRoutes.novoAchado,
      AppRoutes.prestacaoContas,
      AppRoutes.novoAviso,
    ];

    for (final largura in [320.0, 360.0, 412.0]) {
      testWidgets('novas telas em $largura px', (tester) async {
        await abrirApp(tester, tela: Size(largura, 900));
        store.escolherPerfil(PerfilDeAcesso.sindico);
        await tester.pumpAndSettle();

        for (final rota in rotas) {
          await irPara(tester, rota);
          expect(tester.takeException(), isNull, reason: rota);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }

        await abrirAba(tester, 'Avisos');
        await abrirAba(tester, 'Mais');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
