import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/estado/gerador_de_codigo.dart';

import 'helpers.dart';

/// Devolve os valores na ordem indicada.
class _Sequencia implements Random {
  _Sequencia(this.valores);

  final List<int> valores;
  var _posicao = 0;

  @override
  int nextInt(int max) => valores[_posicao++];

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  final store = AppStore.instance;
  carregarDadosAntesDeCadaTeste();

  final inicio = DateTime(2026, 10, 30, 9);

  Entrega cadastrar() => store.cadastrarEntrega(
    tipo: TipoEntrega.comida,
    local: LocalDeRecebimento.portaria,
    estabelecimento: 'Lanchonete',
  )!;

  void avancar(Duration tempo) => fixarHorario(inicio.add(tempo));

  group('Cadastro e código', () {
    test('gera código de seis dígitos válido por 60 minutos', () {
      fixarHorario(inicio);
      final entrega = cadastrar();

      expect(entrega.codigo.valor, matches(RegExp(r'^\d{6}$')));
      expect(entrega.codigo.expiraEm, inicio.add(const Duration(minutes: 60)));
      expect(entrega.statusEm(store.agora), StatusEntrega.aguardando);
      expect(entrega.historico.single.descricao, contains('neste aparelho'));
    });

    test('gerador preserva zeros à esquerda', () {
      expect(GeradorDeCodigo(_Sequencia([42])).gerar({}), '000042');
    });

    test('gerador evita códigos já emitidos', () {
      final gerador = GeradorDeCodigo(_Sequencia([123456, 123456, 654321]));

      expect(gerador.gerar({'123456'}), '654321');
    });

    test('entregas ativas não repetem código', () {
      fixarHorario(inicio);
      store.geradorDeCodigo = GeradorDeCodigo(
        _Sequencia([111111, 111111, 222222]),
      );
      addTearDown(() => store.geradorDeCodigo = GeradorDeCodigo());

      final primeira = cadastrar();
      final segunda = cadastrar();

      expect(primeira.codigo.valor, '111111');
      expect(segunda.codigo.valor, '222222');
    });
  });

  group('Expiração e renovação', () {
    test('expira exatamente ao fim da validade', () {
      fixarHorario(inicio);
      final entrega = cadastrar();

      avancar(const Duration(minutes: 59));
      expect(entrega.statusEm(store.agora), StatusEntrega.aguardando);
      expect(entrega.codigo.valido(store.agora), isTrue);

      avancar(const Duration(minutes: 60));
      expect(entrega.statusEm(store.agora), StatusEntrega.expirada);
      expect(entrega.codigo.valido(store.agora), isFalse);
      expect(
        entrega.historicoEm(store.agora).last.descricao,
        'Código expirado',
      );
    });

    test('não renova antes de expirar', () {
      fixarHorario(inicio);
      final entrega = cadastrar();
      final codigo = entrega.codigo.valor;

      expect(store.renovarCodigo(entrega), isFalse);
      expect(entrega.codigo.valor, codigo);
    });

    test('renovar invalida o anterior e não reutiliza o código', () {
      fixarHorario(inicio);
      store.geradorDeCodigo = GeradorDeCodigo(
        _Sequencia([111111, 111111, 333333]),
      );
      addTearDown(() => store.geradorDeCodigo = GeradorDeCodigo());
      final entrega = cadastrar();
      final anterior = entrega.codigo;

      avancar(const Duration(minutes: 61));
      expect(store.renovarCodigo(entrega), isTrue);

      expect(entrega.codigo.valor, '333333');
      expect(anterior.estado, EstadoDoCodigo.substituido);
      expect(anterior.valido(store.agora), isFalse);
      expect(entrega.codigosAnteriores, [anterior]);
      expect(entrega.statusEm(store.agora), StatusEntrega.aguardando);
      expect(
        entrega.codigo.expiraEm,
        store.agora.add(const Duration(minutes: 60)),
      );
    });
  });

  group('Cancelamento', () {
    test('cancela e invalida o código', () {
      fixarHorario(inicio);
      final entrega = cadastrar();

      expect(store.cancelarEntrega(entrega), isTrue);

      expect(entrega.status, StatusEntrega.cancelada);
      expect(entrega.codigo.estado, EstadoDoCodigo.cancelado);
      expect(entrega.codigo.valido(store.agora), isFalse);
      expect(store.renovarCodigo(entrega), isFalse);
      expect(store.cancelarEntrega(entrega), isFalse);
    });

    test('não cancela depois da chegada do entregador', () {
      fixarHorario(inicio);
      final entrega = cadastrar();
      store.simularStatusDaPortaria(entrega, StatusEntrega.entregadorChegou);

      expect(store.cancelarEntrega(entrega), isFalse);
      expect(entrega.status, StatusEntrega.entregadorChegou);
    });
  });

  group('Transições', () {
    test('morador não altera estados reservados à portaria', () {
      for (final status in [
        StatusEntrega.entregadorChegou,
        StatusEntrega.recebidaNaPortaria,
        StatusEntrega.entregueAoMorador,
      ]) {
        expect(
          TransicoesDeEntrega.permitida(
            PerfilDeAcesso.morador,
            StatusEntrega.aguardando,
            status,
          ),
          isFalse,
        );
      }
    });

    test('administração não altera o andamento', () {
      expect(
        TransicoesDeEntrega.para(
          PerfilDeAcesso.administracao,
          StatusEntrega.aguardando,
        ),
        isEmpty,
      );
    });

    test('simulação segue a sequência e consome o código', () {
      fixarHorario(inicio);
      final entrega = cadastrar();

      expect(
        store.simularStatusDaPortaria(entrega, StatusEntrega.entregueAoMorador),
        isFalse,
      );
      store.simularStatusDaPortaria(entrega, StatusEntrega.entregadorChegou);
      expect(entrega.codigo.estado, EstadoDoCodigo.ativo);

      store.simularStatusDaPortaria(entrega, StatusEntrega.recebidaNaPortaria);
      expect(entrega.codigo.estado, EstadoDoCodigo.usado);
      expect(entrega.codigo.valido(store.agora), isFalse);

      store.simularStatusDaPortaria(entrega, StatusEntrega.entregueAoMorador);
      expect(store.passosSimulaveis(entrega), isEmpty);
      expect(entrega.historico.last.demonstrativo, isTrue);
      expect(entrega.historico.last.descricao, contains('simulação'));
    });

    test('entrega expirada não avança na simulação', () {
      fixarHorario(inicio);
      final entrega = cadastrar();

      avancar(const Duration(minutes: 60));

      expect(
        store.simularStatusDaPortaria(entrega, StatusEntrega.entregadorChegou),
        isFalse,
      );
    });
  });

  group('Regras do condomínio', () {
    test('modalidades definem os locais permitidos', () {
      const portaria = RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.somentePortaria,
      );
      const porta = RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.portaComAutorizacao,
      );
      const ambas = RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.ambas,
      );

      expect(portaria.permite(LocalDeRecebimento.porta), isFalse);
      expect(porta.permite(LocalDeRecebimento.portaria), isFalse);
      expect(ambas.permite(LocalDeRecebimento.portaria), isTrue);
      expect(ambas.permite(LocalDeRecebimento.porta), isTrue);
    });

    test('recusa local que contraria as regras', () {
      fixarHorario(inicio);
      store.regrasDeRecebimento = const RegrasDeRecebimento(
        modalidade: ModalidadeDeRecebimento.somentePortaria,
      );

      final entrega = store.cadastrarEntrega(
        tipo: TipoEntrega.mercado,
        local: LocalDeRecebimento.porta,
      );

      expect(entrega, isNull);
      expect(store.entregas, isEmpty);
    });
  });
}
