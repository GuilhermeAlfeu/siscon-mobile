import 'package:flutter/material.dart';

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

const _diasDaSemana = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

String _mes(DateTime data) => _meses[data.month - 1];

/// 28/10/2026
String formatarData(DateTime data) => '${formatarDiaMes(data)}/${data.year}';

/// 28/10
String formatarDiaMes(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}';

/// 14:30
String formatarHora(TimeOfDay hora) =>
    '${_doisDigitos(hora.hour)}:${_doisDigitos(hora.minute)}';

/// 28
String formatarDia(DateTime data) => _doisDigitos(data.day);

/// OUT
String mesAbreviado(DateTime data) => _mes(data).substring(0, 3).toUpperCase();

/// 05 nov
String dataCurta(DateTime data) =>
    '${formatarDia(data)} ${_mes(data).substring(0, 3)}';

/// 05 de novembro de 2026
String dataPorExtenso(DateTime data) =>
    '${formatarDia(data)} de ${_mes(data)} de ${data.year}';

/// Outubro 2026
String mesEAno(DateTime data) {
  final mes = _mes(data);
  return '${mes[0].toUpperCase()}${mes.substring(1)} ${data.year}';
}

/// Quarta-feira, 28/10
String diaDaSemana(DateTime data) =>
    '${_diasDaSemana[data.weekday - 1]}, ${formatarDiaMes(data)}';

/// HOJE, 08:30 · ONTEM · 26/10
String momentoDaPublicacao(DateTime publicadoEm, DateTime agora) {
  return switch (diasEntre(publicadoEm, agora)) {
    0 => 'HOJE, ${formatarHora(TimeOfDay.fromDateTime(publicadoEm))}',
    1 => 'ONTEM',
    _ => formatarDiaMes(publicadoEm),
  };
}

/// Situação do vencimento a partir dos dias que faltam.
String prazoDeVencimento(int dias) => switch (dias) {
  0 => 'Vence hoje',
  1 => 'Falta 1 dia para o vencimento',
  -1 => 'Vencida há 1 dia',
  < 0 => 'Vencida há ${-dias} dias',
  _ => 'Faltam $dias dias para o vencimento',
};

/// 09:30
String formatarHoraDe(DateTime momento) =>
    formatarHora(TimeOfDay.fromDateTime(momento));

/// 28/10/2026 às 09:30
String formatarDataEHora(DateTime momento) =>
    '${formatarData(momento)} às ${formatarHoraDe(momento)}';

/// 14:00 às 16:00
String formatarIntervalo(TimeOfDay inicio, TimeOfDay fim) =>
    '${formatarHora(inicio)} às ${formatarHora(fim)}';

/// R$ 1.685,00
String formatarMoeda(int centavos) {
  final reais = (centavos ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return 'R\$ $reais,${_doisDigitos(centavos % 100)}';
}

/// Lê valores como 1.234,56, 1234,5 ou 1234; null se o texto for inválido.
int? centavosDeTexto(String texto) {
  final limpo = texto.trim().replaceAll('.', '').replaceAll(',', '.');
  final reais = double.tryParse(limpo);
  return reais == null ? null : (reais * 100).round();
}

/// Dias de calendário entre duas datas, ignorando o horário.
int diasEntre(DateTime inicio, DateTime fim) {
  final de = DateTime.utc(inicio.year, inicio.month, inicio.day);
  final ate = DateTime.utc(fim.year, fim.month, fim.day);
  return ate.difference(de).inDays;
}

String saudacaoPara(DateTime agora) {
  if (agora.hour >= 5 && agora.hour < 12) return 'Bom dia';
  if (agora.hour >= 12 && agora.hour < 18) return 'Boa tarde';
  return 'Boa noite';
}
