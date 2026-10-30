import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Guarda a foto do morador no próprio aparelho.
abstract interface class FotoPerfilStorage {
  Future<Uint8List?> carregar();
  Future<void> salvar(Uint8List bytes);
  Future<void> remover();
}

/// Copia a foto para a pasta privada do app, em vez de guardar o caminho da
/// galeria, que pode deixar de existir.
class FotoPerfilLocal implements FotoPerfilStorage {
  FotoPerfilLocal({Future<Directory> Function()? diretorioBase})
    : _diretorioBase = diretorioBase ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _diretorioBase;

  Future<File> get _arquivo async {
    final base = await _diretorioBase();
    return File('${base.path}${Platform.pathSeparator}foto_perfil.img');
  }

  @override
  Future<Uint8List?> carregar() async {
    if (kIsWeb) return null;
    try {
      final arquivo = await _arquivo;
      return await arquivo.exists() ? await arquivo.readAsBytes() : null;
    } on Exception {
      // Foto ilegível ou armazenamento indisponível: volta às iniciais.
      return null;
    }
  }

  @override
  Future<void> salvar(Uint8List bytes) async {
    if (kIsWeb) return;
    final arquivo = await _arquivo;
    await arquivo.parent.create(recursive: true);
    // Grava em arquivo temporário para não corromper a foto atual.
    final temporario = File('${arquivo.path}.tmp');
    await temporario.writeAsBytes(bytes, flush: true);
    await temporario.rename(arquivo.path);
  }

  @override
  Future<void> remover() async {
    if (kIsWeb) return;
    final arquivo = await _arquivo;
    if (await arquivo.exists()) await arquivo.delete();
  }
}
