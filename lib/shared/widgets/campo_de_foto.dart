import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';
import 'package:siscon_mobile/core/services/servicos.dart';

/// Abre a galeria e avisa o morador se algo falhar.
Future<Uint8List?> escolherImagem(BuildContext context) async {
  try {
    return await Servicos.seletorDeImagem.selecionarDaGaleria();
  } on FalhaAoSelecionarImagem catch (falha) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(falha.mensagem)));
    }
    return null;
  }
}

/// Foto opcional de um formulário.
class CampoDeFoto extends StatelessWidget {
  const CampoDeFoto({super.key, required this.foto, required this.aoMudar});

  final Uint8List? foto;
  final ValueChanged<Uint8List?> aoMudar;

  Future<void> _escolher(BuildContext context) async {
    final escolhida = await escolherImagem(context);
    if (escolhida != null) aoMudar(escolhida);
  }

  @override
  Widget build(BuildContext context) {
    final imagem = foto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (imagem != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(imagem, height: 140, fit: BoxFit.cover),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: () => _escolher(context),
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(imagem == null ? 'Adicionar foto' : 'Trocar foto'),
        ),
        if (imagem != null)
          TextButton(
            onPressed: () => aoMudar(null),
            child: const Text('Remover foto'),
          ),
      ],
    );
  }
}
