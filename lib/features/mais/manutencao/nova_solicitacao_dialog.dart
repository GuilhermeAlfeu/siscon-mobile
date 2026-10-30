import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class NovaSolicitacaoDialog extends StatefulWidget {
  const NovaSolicitacaoDialog({super.key});

  @override
  State<NovaSolicitacaoDialog> createState() => _NovaSolicitacaoDialogState();
}

class _NovaSolicitacaoDialogState extends State<NovaSolicitacaoDialog> {
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  String _categoria = 'Elétrica';

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_titulo.text.trim().isEmpty || _descricao.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha assunto e descrição.')),
      );
      return;
    }
    Navigator.pop(
      context,
      Solicitacao(
        titulo: _titulo.text.trim(),
        descricao: _descricao.text.trim(),
        categoria: _categoria,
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
            TextField(
              controller: _titulo,
              decoration: decoracaoCampo('Local ou assunto'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              maxLines: 3,
              decoration: decoracaoCampo('Descrição'),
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
