import 'dart:convert';
import 'dart:typed_data';

/// Conversões comuns dos modelos para o estado salvo no aparelho.
typedef Json = Map<String, dynamic>;

String? fotoParaJson(Uint8List? foto) =>
    foto == null ? null : base64Encode(foto);

Uint8List? fotoDeJson(Object? valor) =>
    valor is String ? base64Decode(valor) : null;

DateTime? dataOpcional(Object? valor) =>
    valor is String ? DateTime.parse(valor) : null;

List<T> listaDeJson<T>(Object? valor, T Function(Json) converter) => [
  for (final item in valor as List? ?? const []) converter(item as Json),
];
