import 'package:flutter/material.dart' show TimeOfDay;

import 'package:siscon_mobile/data/models/json.dart';

enum TipoEspaco { churrasqueira, salaoDeFestas, quadra }

class Espaco {
  const Espaco({
    required this.tipo,
    required this.nome,
    required this.descricao,
    required this.horaAbertura,
    required this.horaFechamento,
  });

  final TipoEspaco tipo;
  final String nome;
  final String descricao;
  final int horaAbertura;
  final int horaFechamento;

  String get horario => 'Das ${horaAbertura}h às ${horaFechamento}h';

  bool aceitaIntervalo(TimeOfDay inicio, TimeOfDay fim) {
    final minutoInicial = _minutos(inicio);
    final minutoFinal = _minutos(fim);
    return minutoInicial >= horaAbertura * 60 &&
        minutoFinal <= horaFechamento * 60 &&
        minutoFinal > minutoInicial;
  }

  int _minutos(TimeOfDay hora) => hora.hour * 60 + hora.minute;
}

class Reserva {
  Reserva(this.espaco, this.data, this.inicio, this.fim);

  factory Reserva.deJson(Json json) => Reserva(
    json['espaco'] as String,
    DateTime.parse(json['data'] as String),
    _horaDe(json['inicio'] as int),
    _horaDe(json['fim'] as int),
  );

  static TimeOfDay _horaDe(int minutos) =>
      TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60);

  final String espaco;
  final DateTime data;
  final TimeOfDay inicio;
  final TimeOfDay fim;

  DateTime get inicioEm => _em(inicio);
  DateTime get fimEm => _em(fim);

  /// Só reservas que ainda não começaram podem ser canceladas.
  bool podeCancelar(DateTime agora) => inicioEm.isAfter(agora);

  String situacao(DateTime agora) {
    if (podeCancelar(agora)) return 'Agendada';
    return fimEm.isAfter(agora) ? 'Em andamento' : 'Encerrada';
  }

  DateTime _em(TimeOfDay hora) =>
      DateTime(data.year, data.month, data.day, hora.hour, hora.minute);

  Json paraJson() => {
    'espaco': espaco,
    'data': data.toIso8601String(),
    'inicio': inicio.hour * 60 + inicio.minute,
    'fim': fim.hour * 60 + fim.minute,
  };
}
