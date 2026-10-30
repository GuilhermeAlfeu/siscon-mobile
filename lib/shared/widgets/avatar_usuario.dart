import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';

/// Foto circular do morador; sem foto, mostra as iniciais.
class AvatarUsuario extends StatelessWidget {
  const AvatarUsuario({
    super.key,
    required this.iniciais,
    required this.foto,
    this.tamanho = 42,
    this.fundo = Colors.white,
  });

  final String iniciais;
  final Uint8List? foto;
  final double tamanho;
  final Color fundo;

  Widget get _iniciais => Center(
    child: Text(
      iniciais,
      style: TextStyle(
        fontSize: tamanho * 0.31,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final imagem = foto;

    return Container(
      width: tamanho,
      height: tamanho,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
      child: imagem == null
          ? _iniciais
          : Image.memory(
              imagem,
              width: tamanho,
              height: tamanho,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _iniciais,
            ),
    );
  }
}
