import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';
import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

void _avisar(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
}

/// Sem foto, abre a galeria; com foto, oferece trocar ou remover.
Future<void> gerenciarFotoPerfil(BuildContext context) async {
  if (AppStore.instance.fotoPerfil == null) return _escolherFoto(context);

  final acao = await showModalBottomSheet<_AcaoFoto>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.photo_library_outlined,
              color: AppColors.primary,
            ),
            title: const Text('Trocar foto'),
            onTap: () => Navigator.pop(sheet, _AcaoFoto.trocar),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.accent),
            title: const Text('Remover foto'),
            onTap: () => Navigator.pop(sheet, _AcaoFoto.remover),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (acao) {
    case _AcaoFoto.trocar:
      await _escolherFoto(context);
    case _AcaoFoto.remover:
      await _removerFoto(context);
    case null:
      break;
  }
}

enum _AcaoFoto { trocar, remover }

Future<void> _escolherFoto(BuildContext context) async {
  final Uint8List? bytes;
  try {
    bytes = await Servicos.seletorDeImagem.selecionarDaGaleria();
  } on FalhaAoSelecionarImagem catch (falha) {
    if (context.mounted) _avisar(context, falha.mensagem);
    return;
  }
  if (bytes == null || !context.mounted) return;

  final confirmada = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Usar esta foto?'),
      content: Center(
        heightFactor: 1,
        child: ClipOval(
          child: Image.memory(
            bytes!,
            width: 180,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Usar foto'),
        ),
      ],
    ),
  );
  if (confirmada != true) return;

  try {
    await AppStore.instance.salvarFotoPerfil(bytes);
  } on Exception {
    if (context.mounted) {
      _avisar(context, 'Não foi possível salvar a foto neste aparelho.');
    }
  }
}

Future<void> _removerFoto(BuildContext context) async {
  final confirmado = await confirmarAcao(
    context,
    titulo: 'Remover foto',
    mensagem: 'Remover sua foto e voltar a mostrar as iniciais?',
    acao: 'Remover',
  );
  if (!confirmado) return;
  try {
    await AppStore.instance.removerFotoPerfil();
  } on Exception {
    if (context.mounted) {
      _avisar(context, 'Não foi possível remover a foto.');
    }
  }
}
