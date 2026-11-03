import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/campo_de_foto.dart';

class NovaSolicitacaoDialog extends StatefulWidget {
  const NovaSolicitacaoDialog({super.key});

  @override
  State<NovaSolicitacaoDialog> createState() => _NovaSolicitacaoDialogState();
}

class _NovaSolicitacaoDialogState extends State<NovaSolicitacaoDialog> {
  final _local = TextEditingController();
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  String _categoria = Solicitacao.categorias.first;
  Uint8List? _foto;

  @override
  void dispose() {
    _local.dispose();
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _enviar() {
    final campos = [_local, _titulo, _descricao];
    if (campos.any((campo) => campo.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha local, assunto e descrição.')),
      );
      return;
    }
    final store = AppStore.instance;
    final agora = store.agora;
    Navigator.pop(
      context,
      Solicitacao(
        id: store.novoId('solicitacao'),
        titulo: _titulo.text.trim(),
        local: _local.text.trim(),
        descricao: _descricao.text.trim(),
        categoria: _categoria,
        criadaEm: agora,
        foto: _foto,
        historico: [
          EventoSolicitacao(
            data: agora,
            descricao: 'Solicitação registrada neste aparelho',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova solicitação'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              decoration: decoracaoCampo('Categoria'),
              items: Solicitacao.categorias
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => _categoria = v ?? _categoria),
            ),
            const SizedBox(height: 12),
            TextField(controller: _local, decoration: decoracaoCampo('Local')),
            const SizedBox(height: 12),
            TextField(
              controller: _titulo,
              decoration: decoracaoCampo('Assunto'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              maxLines: 3,
              decoration: decoracaoCampo('Descrição'),
            ),
            const SizedBox(height: 12),
            CampoDeFoto(
              foto: _foto,
              aoMudar: (foto) => setState(() => _foto = foto),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _enviar, child: const Text('Enviar')),
      ],
    );
  }
}
