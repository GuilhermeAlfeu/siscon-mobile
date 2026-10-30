import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/core/services/foto_perfil_storage.dart';
import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';
import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/repositories/mock_siscon_repository.dart';
import 'package:siscon_mobile/shared/widgets/avatar_usuario.dart';

import 'helpers.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _SeletorFalso implements SeletorDeImagem {
  _SeletorFalso({this.imagem, this.falha});

  final Uint8List? imagem;
  final FalhaAoSelecionarImagem? falha;

  @override
  Future<Uint8List?> selecionarDaGaleria() async {
    if (falha != null) throw falha!;
    return imagem;
  }
}

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  Future<void> abrirApp(WidgetTester tester) async {
    usarTela(tester, telaAlta);
    fixarHorario(DateTime(2026, 10, 30, 9));
    await tester.pumpWidget(const SisconApp());
    await tester.pumpAndSettle();
  }

  Future<void> abrirPerfil(WidgetTester tester, SeletorDeImagem seletor) async {
    Servicos.seletorDeImagem = seletor;
    await abrirApp(tester);
    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();
  }

  Future<void> tocarNaCamera(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.photo_camera_outlined));
    await tester.pumpAndSettle();
  }

  group('Cabeçalho', () {
    testWidgets('condomínio abre o painel com bloco e apartamento', (
      tester,
    ) async {
      await abrirApp(tester);

      await tester.tap(find.text('Jardim das Oliveiras'));
      await tester.pumpAndSettle();

      final painel = find.byType(BottomSheet);
      expect(
        find.descendant(
          of: painel,
          matching: find.text('Jardim das Oliveiras'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: painel, matching: find.text('Bloco B')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: painel, matching: find.text('Apto 204')),
        findsOneWidget,
      );
    });

    testWidgets('a seta também abre o painel', (tester) async {
      await abrirApp(tester);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
      await tester.pumpAndSettle();

      expect(find.text('Sua unidade cadastrada'), findsOneWidget);
    });

    testWidgets('avatar abre Meu Perfil e volta, inclusive em outras abas', (
      tester,
    ) async {
      await abrirApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Finanças'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('AC'));
      await tester.pumpAndSettle();
      expect(find.text('Meu perfil'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Histórico de pagamentos'), findsOneWidget);
    });

    testWidgets('iniciais seguem o nome salvo', (tester) async {
      await abrirApp(tester);

      store.atualizarPerfil('Beatriz Lima', '', '');
      await tester.pumpAndSettle();

      expect(find.text('BL'), findsOneWidget);
    });
  });

  group('Foto de perfil', () {
    testWidgets('sem foto mostra as iniciais', (tester) async {
      await abrirPerfil(tester, _SeletorFalso());

      expect(find.text('AC'), findsOneWidget);
      expect(find.text('Bloco B · Apto 204'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('confirmar a prévia salva e atualiza o cabeçalho', (
      tester,
    ) async {
      await abrirPerfil(tester, _SeletorFalso(imagem: _png));

      await tocarNaCamera(tester);
      expect(find.text('Usar esta foto?'), findsOneWidget);
      await tester.tap(find.text('Usar foto'));
      await tester.pumpAndSettle();

      expect(store.fotoPerfil, _png);
      expect((Servicos.fotoPerfil as FotoEmMemoria).bytes, _png);
      expect(find.text('AC'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('AC'), findsNothing);
      final avatar = tester.widget<AvatarUsuario>(find.byType(AvatarUsuario));
      expect(avatar.foto, _png);
    });

    testWidgets('cancelar a prévia não altera nada', (tester) async {
      await abrirPerfil(tester, _SeletorFalso(imagem: _png));

      await tocarNaCamera(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(store.fotoPerfil, isNull);
    });

    testWidgets('desistir na galeria não abre a prévia', (tester) async {
      await abrirPerfil(tester, _SeletorFalso());

      await tocarNaCamera(tester);

      expect(find.text('Usar esta foto?'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('falha ao ler a imagem mostra a mensagem', (tester) async {
      await abrirPerfil(
        tester,
        _SeletorFalso(falha: const FalhaAoSelecionarImagem('Sem acesso')),
      );

      await tocarNaCamera(tester);

      expect(find.text('Sem acesso'), findsOneWidget);
      expect(store.fotoPerfil, isNull);
    });

    testWidgets('remover volta às iniciais', (tester) async {
      await abrirPerfil(tester, _SeletorFalso(imagem: _png));
      await store.salvarFotoPerfil(_png);
      await tester.pumpAndSettle();

      await tocarNaCamera(tester);
      await tester.tap(find.text('Remover foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(store.fotoPerfil, isNull);
      expect((Servicos.fotoPerfil as FotoEmMemoria).bytes, isNull);
      expect(find.text('AC'), findsOneWidget);
    });

    testWidgets('trocar substitui a foto', (tester) async {
      final outra = Uint8List.fromList([..._png]);
      await abrirPerfil(tester, _SeletorFalso(imagem: outra));
      await store.salvarFotoPerfil(_png);
      await tester.pumpAndSettle();

      await tocarNaCamera(tester);
      await tester.tap(find.text('Trocar foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usar foto'));
      await tester.pumpAndSettle();

      expect(identical(store.fotoPerfil, outra), isTrue);
    });
  });

  group('Persistência local', () {
    late Directory pasta;
    late FotoPerfilLocal armazenamento;

    setUp(() {
      pasta = Directory.systemTemp.createTempSync('siscon_foto');
      armazenamento = FotoPerfilLocal(diretorioBase: () async => pasta);
    });

    tearDown(() => pasta.deleteSync(recursive: true));

    test('a foto volta depois de reiniciar o app', () async {
      await armazenamento.salvar(_png);

      final reiniciado = FotoPerfilLocal(diretorioBase: () async => pasta);

      expect(await reiniciado.carregar(), _png);
    });

    test('store carrega a foto salva na inicialização', () async {
      Servicos.fotoPerfil = armazenamento;
      await armazenamento.salvar(_png);

      await store.carregar(MockSisconRepository());

      expect(store.fotoPerfil, _png);
    });

    test('nova foto substitui a anterior e remover apaga', () async {
      await armazenamento.salvar(Uint8List.fromList([1, 2, 3]));
      await armazenamento.salvar(_png);
      expect(await armazenamento.carregar(), _png);

      await armazenamento.remover();

      expect(await armazenamento.carregar(), isNull);
      expect(pasta.listSync(), isEmpty);
    });

    test('sem foto ou sem armazenamento devolve null', () async {
      expect(await armazenamento.carregar(), isNull);

      final indisponivel = FotoPerfilLocal(
        diretorioBase: () async =>
            throw const FileSystemException('sem acesso'),
      );
      expect(await indisponivel.carregar(), isNull);
    });
  });
}
