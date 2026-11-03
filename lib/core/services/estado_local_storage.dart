import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Guarda o estado do app no próprio aparelho.
abstract interface class EstadoLocalStorage {
  Future<Map<String, dynamic>?> carregar();
  Future<void> salvar(Map<String, dynamic> estado);
}

/// Grava um JSON na pasta privada do app, sem depender de banco de dados.
class EstadoLocalEmArquivo implements EstadoLocalStorage {
  EstadoLocalEmArquivo({Future<Directory> Function()? diretorioBase})
    : _diretorioBase = diretorioBase ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _diretorioBase;

  Future<File> get _arquivo async {
    final base = await _diretorioBase();
    return File('${base.path}${Platform.pathSeparator}estado.json');
  }

  @override
  Future<Map<String, dynamic>?> carregar() async {
    if (kIsWeb) return null;
    try {
      final arquivo = await _arquivo;
      if (!await arquivo.exists()) return null;
      return jsonDecode(await arquivo.readAsString()) as Map<String, dynamic>;
    } on Exception {
      // Arquivo ilegível: o app recomeça com os dados iniciais.
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> salvar(Map<String, dynamic> estado) async {
    if (kIsWeb) return;
    final arquivo = await _arquivo;
    await arquivo.parent.create(recursive: true);
    // Grava em arquivo temporário para não corromper o estado atual.
    final temporario = File('${arquivo.path}.tmp');
    await temporario.writeAsString(jsonEncode(estado), flush: true);
    await temporario.rename(arquivo.path);
  }
}
