import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Falha ao abrir a galeria ou ler a imagem, com mensagem para o morador.
class FalhaAoSelecionarImagem implements Exception {
  const FalhaAoSelecionarImagem(this.mensagem);

  final String mensagem;
}

abstract interface class SeletorDeImagem {
  /// Bytes da imagem escolhida, ou null se o morador desistir.
  Future<Uint8List?> selecionarDaGaleria();
}

class SeletorDaGaleria implements SeletorDeImagem {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> selecionarDaGaleria() async {
    final XFile? arquivo;
    try {
      // Reduz a foto: o avatar não precisa da resolução original.
      arquivo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    } on PlatformException catch (erro) {
      throw FalhaAoSelecionarImagem(
        erro.code.contains('access_denied')
            ? 'Permita o acesso às fotos nas configurações do aparelho.'
            : 'Não foi possível abrir a galeria.',
      );
    }
    if (arquivo == null) return null;

    try {
      final bytes = await arquivo.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      codec.dispose();
      return bytes;
    } on Exception {
      throw const FalhaAoSelecionarImagem(
        'Não foi possível ler esta imagem. Escolha outro arquivo.',
      );
    }
  }
}
