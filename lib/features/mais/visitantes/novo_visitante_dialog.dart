import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

/// O diálogo é dono dos controllers: eles só são descartados depois da
/// animação de saída, quando os campos já saíram da árvore.
class NovoVisitanteDialog extends StatefulWidget {
  const NovoVisitanteDialog({super.key});

  @override
  State<NovoVisitanteDialog> createState() => _NovoVisitanteDialogState();
}

class _NovoVisitanteDialogState extends State<NovoVisitanteDialog> {
  final _nome = TextEditingController();
  final _documento = TextEditingController();
  final _observacao = TextEditingController();
  DateTime _dia = DateTime.now();

  @override
  void dispose() {
    _nome.dispose();
    _documento.dispose();
    _observacao.dispose();
    super.dispose();
  }

  Future<void> _escolherDia() async {
    final escolhido = await showDatePicker(
      context: context,
      initialDate: _dia,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (escolhido != null && mounted) setState(() => _dia = escolhido);
  }

  void _autorizar() {
    final store = AppStore.instance;
    final nome = _nome.text.trim();
    final impedimento = nome.isEmpty
        ? 'Informe o nome do visitante.'
        : store.validarVisitante(nome, _dia);
    if (impedimento != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(impedimento)));
      return;
    }
    Navigator.pop(
      context,
      Visitante(
        id: store.novoId('visitante'),
        nome: nome,
        dataDaVisita: _dia,
        documento: _documento.text.trim(),
        observacao: _observacao.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo visitante'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nome,
              decoration: decoracaoCampo('Nome do visitante'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _documento,
              decoration: decoracaoCampo('Documento (opcional)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _observacao,
              decoration: decoracaoCampo('Observação (opcional)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _escolherDia,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(formatarData(_dia)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _autorizar, child: const Text('Autorizar')),
      ],
    );
  }
}
