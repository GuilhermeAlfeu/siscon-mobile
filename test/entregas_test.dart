import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/data/app_store.dart';

import 'helpers.dart';

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  const codigo = 'AB12-99';
  final inicio = DateTime(2026, 10, 30, 9);

  Entrega registrar({String codigoDoApp = codigo}) =>
      store.registrarEntrega(tipo: TipoEntrega.comida, codigo: codigoDoApp)!;

  group('Cadastro', () {
    test('identifica a unidade pelo cadastro do morador', () {
      fixarHorario(inicio);
      final entrega = registrar();

      expect(entrega.unidade.condominio, 'Jardim das Oliveiras');
      expect(entrega.unidade.descricao, 'Bloco B · Apto 204');
      expect(entrega.status, StatusEntrega.aguardando);
      expect(entrega.criadaEm, inicio);
    });

    test('código é opcional', () {
      fixarHorario(inicio);

      expect(registrar(codigoDoApp: '').temCodigo, isFalse);
    });

    test('título usa o tipo e o estabelecimento informado', () {
      fixarHorario(inicio);
      final outro = store.registrarEntrega(
        tipo: TipoEntrega.farmacia,
        estabelecimento: 'iFood',
      )!;

      expect(registrar().titulo, 'Comida');
      expect(outro.titulo, 'Farmácia · iFood');
    });
  });

  group('Privacidade do código', () {
    test('só morador e portaria podem consultar', () {
      fixarHorario(inicio);
      final entrega = registrar();

      expect(entrega.codigoPara(PerfilDeAcesso.morador), codigo);
      expect(entrega.codigoPara(PerfilDeAcesso.portaria), codigo);
      expect(entrega.codigoPara(PerfilDeAcesso.administracao), isNull);
    });

    test('não vaza por texto, histórico nem alerta', () {
      fixarHorario(inicio);
      final entrega = registrar();
      final alerta = store.alertaDaEntrega(entrega);

      expect(CodigoDoAplicativo(codigo).toString(), isNot(contains(codigo)));
      expect(entrega.toString(), isNot(contains(codigo)));
      expect(alerta.titulo, isNot(contains(codigo)));
      expect(alerta.detalhe, isNot(contains(codigo)));
      expect(alerta.chave, isNot(contains(codigo)));
      expect(
        entrega.historico.map((e) => e.descricao).join(),
        isNot(contains(codigo)),
      );
    });

    test('consultar o código não marca como recebida', () {
      fixarHorario(inicio);
      final entrega = registrar();

      entrega.codigoPara(PerfilDeAcesso.portaria);

      expect(entrega.status, StatusEntrega.aguardando);
    });

    test('morador remove o código e o registro continua', () {
      fixarHorario(inicio);
      final entrega = registrar();

      store.removerCodigoDaEntrega(entrega);

      expect(entrega.temCodigo, isFalse);
      expect(entrega.codigoPara(PerfilDeAcesso.morador), isNull);
      expect(entrega.status, StatusEntrega.aguardando);
      expect(entrega.historico.last.descricao, 'Código removido pelo morador');
    });
  });

  group('Status', () {
    test('cancelar descarta o código e é definitivo', () {
      fixarHorario(inicio);
      final entrega = registrar();

      expect(store.cancelarEntrega(entrega), isTrue);

      expect(entrega.status, StatusEntrega.cancelada);
      expect(entrega.temCodigo, isFalse);
      expect(store.cancelarEntrega(entrega), isFalse);
    });

    test('morador não confirma recebimento; só a portaria poderá', () {
      expect(
        TransicoesDeEntrega.permitida(
          PerfilDeAcesso.morador,
          StatusEntrega.aguardando,
          StatusEntrega.recebida,
        ),
        isFalse,
      );
      expect(
        TransicoesDeEntrega.permitida(
          PerfilDeAcesso.portaria,
          StatusEntrega.aguardando,
          StatusEntrega.recebida,
        ),
        isTrue,
      );
      expect(
        TransicoesDeEntrega.permitida(
          PerfilDeAcesso.administracao,
          StatusEntrega.aguardando,
          StatusEntrega.recebida,
        ),
        isFalse,
      );
    });

    test('entrega recebida não pode ser cancelada pelo morador', () {
      fixarHorario(inicio);
      final entrega = registrar()..status = StatusEntrega.recebida;

      expect(store.cancelarEntrega(entrega), isFalse);
      expect(entrega.status, StatusEntrega.recebida);
    });
  });

  group('Alertas', () {
    String tituloDe(Entrega e) =>
        store.alertas.singleWhere((a) => a.itemId == e.id).titulo;

    test('cadastrada e cancelada, um alerta por vez', () {
      fixarHorario(inicio);
      final entrega = registrar();
      expect(tituloDe(entrega), 'Entrega cadastrada');

      store.cancelarEntrega(entrega);

      expect(tituloDe(entrega), 'Entrega cancelada');
    });

    test('nenhuma ação local gera aviso de recebimento', () {
      fixarHorario(inicio);
      final entrega = registrar();
      store.removerCodigoDaEntrega(entrega);
      store.cancelarEntrega(entrega);

      expect(
        store.alertas.any((a) => a.titulo.startsWith('Entrega recebida')),
        isFalse,
      );
    });

    test('aviso de recebimento fica pronto para dados da portaria', () {
      fixarHorario(inicio);
      final entrega = registrar()..status = StatusEntrega.recebida;

      expect(tituloDe(entrega), 'Entrega recebida pela portaria');
    });

    test('alerta visto não volta, e o sino acompanha', () {
      fixarHorario(inicio);
      store.alternarPreferencia('Avisos', false);
      store.alternarPreferencia('Encomendas', false);
      store.alternarPreferencia('Financeiro', false);
      expect(store.temAlertas, isFalse);

      final entrega = registrar();
      expect(store.temAlertas, isTrue);

      store.marcarAlertaVisto(store.alertas.single);
      expect(store.temAlertas, isFalse);

      store.cancelarEntrega(entrega);
      expect(store.temAlertas, isTrue);
    });

    test('preferência de entregas desliga os alertas', () {
      fixarHorario(inicio);
      registrar();

      store.alternarPreferencia('Entregas', false);

      expect(store.alertas.any((a) => a.tipo == TipoAlerta.entrega), isFalse);
    });
  });

  test('regras do condomínio são apenas descritivas para o morador', () {
    expect(store.regrasDeRecebimento.modalidade, ModalidadeDeRecebimento.ambas);
  });
}
