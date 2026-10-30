import 'package:flutter_test/flutter_test.dart';

import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/mock/mock_data.dart';

import 'helpers.dart';

void main() {
  carregarDadosAntesDeCadaTeste();

  final store = AppStore.instance;
  final hoje = DateTime(2026, 10, 30);

  group('Próxima reserva', () {
    test('ordena por data e horário, não por ordem de criação', () {
      fixarHorario(DateTime(2026, 10, 30, 8));
      store.adicionarReserva(reserva('Quadra', hoje, 18, 19));
      store.adicionarReserva(reserva('Salão', hoje, 10, 11));
      store.adicionarReserva(
        reserva('Churrasqueira', DateTime(2026, 11, 2), 12, 14),
      );

      expect(store.reservas.map((r) => r.espaco), [
        'Salão',
        'Quadra',
        'Churrasqueira',
      ]);
      expect(store.proximaReserva?.espaco, 'Salão');
    });

    test('ignora a reserva de hoje que já terminou', () {
      fixarHorario(DateTime(2026, 10, 30, 15));
      store.adicionarReserva(reserva('Salão', hoje, 10, 11));
      store.adicionarReserva(reserva('Quadra', hoje, 18, 19));

      expect(store.proximaReserva?.espaco, 'Quadra');
    });

    test('mantém a reserva em andamento', () {
      fixarHorario(DateTime(2026, 10, 30, 10, 30));
      store.adicionarReserva(reserva('Salão', hoje, 10, 11));

      expect(store.proximaReserva?.espaco, 'Salão');
    });

    test('é nula sem reservas futuras', () {
      fixarHorario(DateTime(2026, 10, 30, 15));
      store.adicionarReserva(reserva('Salão', hoje, 10, 11));

      expect(store.proximaReserva, isNull);
    });
  });

  group('Validação de reserva', () {
    test('recusa horário passado de hoje e data passada', () {
      fixarHorario(DateTime(2026, 10, 30, 15));

      expect(store.validarReserva(reserva('Salão', hoje, 10, 11)), isNotNull);
      expect(
        store.validarReserva(reserva('Salão', DateTime(2026, 10, 29), 18, 19)),
        isNotNull,
      );
    });

    test('aceita horário futuro de hoje', () {
      fixarHorario(DateTime(2026, 10, 30, 15));

      expect(store.validarReserva(reserva('Salão', hoje, 16, 17)), isNull);
    });

    test('recusa conflito só no mesmo espaço', () {
      fixarHorario(DateTime(2026, 10, 30, 8));
      store.adicionarReserva(reserva('Salão', hoje, 10, 12));

      expect(store.validarReserva(reserva('Salão', hoje, 11, 13)), isNotNull);
      expect(store.validarReserva(reserva('Quadra', hoje, 11, 13)), isNull);
      expect(store.validarReserva(reserva('Salão', hoje, 12, 13)), isNull);
    });
  });

  group('Perfil', () {
    test('mantém as iniciais se o nome não mudar', () {
      fixarHorario(hoje);
      store.atualizarPerfil('Ana', '1199', '');

      expect(store.iniciais, MockData.usuario.iniciais);
    });

    test('calcula iniciais e primeiro nome', () {
      fixarHorario(hoje);
      store.atualizarPerfil('beatriz souza lima', '', '');
      expect(store.iniciais, 'BL');
      expect(store.primeiroNome, 'beatriz');

      store.atualizarPerfil('Carla', '', '');
      expect(store.iniciais, 'C');
    });
  });

  group('Indicadores por data', () {
    test('cobrança conta os dias até o vencimento', () {
      final cobranca = MockData.cobrancasEmAberto.first;

      expect(cobranca.diasParaVencer(DateTime(2026, 10, 30, 23)), 6);
      expect(cobranca.vencida(DateTime(2026, 11, 5, 23)), isFalse);
      expect(cobranca.vencida(DateTime(2026, 11, 6)), isTrue);
    });

    test('aviso de evento passado encerra e deixa de ser não lido', () {
      final limpeza = MockData.avisos.first;

      expect(limpeza.naoLido(DateTime(2026, 10, 28, 20)), isTrue);
      expect(limpeza.encerrado(DateTime(2026, 10, 29)), isTrue);
      expect(limpeza.naoLido(DateTime(2026, 10, 29)), isFalse);
    });
  });

  group('Formatadores', () {
    test('datas em pt-BR', () {
      final data = DateTime(2026, 3, 5);

      expect(formatarData(data), '05/03/2026');
      expect(mesAbreviado(data), 'MAR');
      expect(dataCurta(data), '05 mar');
      expect(dataPorExtenso(data), '05 de março de 2026');
      expect(mesEAno(data), 'Março 2026');
      expect(diaDaSemana(DateTime(2026, 10, 28)), 'Quarta-feira, 28/10');
    });

    test('momento da publicação', () {
      final publicado = DateTime(2026, 10, 27, 8, 30);

      expect(
        momentoDaPublicacao(publicado, DateTime(2026, 10, 27, 20)),
        'HOJE, 08:30',
      );
      expect(momentoDaPublicacao(publicado, DateTime(2026, 10, 28)), 'ONTEM');
      expect(momentoDaPublicacao(publicado, DateTime(2026, 10, 30)), '27/10');
    });

    test('saudação muda às 5h, 12h e 18h', () {
      String em(int hora) => saudacaoPara(DateTime(2026, 10, 30, hora));

      expect(em(4), 'Boa noite');
      expect(em(5), 'Bom dia');
      expect(em(11), 'Bom dia');
      expect(em(12), 'Boa tarde');
      expect(em(17), 'Boa tarde');
      expect(em(18), 'Boa noite');
    });
  });
}
