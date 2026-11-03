import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class NovoAvisoPage extends StatefulWidget {
  const NovoAvisoPage({super.key});

  @override
  State<NovoAvisoPage> createState() => _NovoAvisoPageState();
}

class _NovoAvisoPageState extends State<NovoAvisoPage> {
  final _store = AppStore.instance;
  final _titulo = TextEditingController();
  final _horario = TextEditingController();
  final _descricao = TextEditingController();
  final _local = TextEditingController();
  CategoriaAviso _categoria = CategoriaAviso.manutencao;
  late DateTime _data = _store.agora;

  bool get _portaria => _store.perfilAtivo == PerfilDeAcesso.portaria;

  @override
  void dispose() {
    _titulo.dispose();
    _horario.dispose();
    _descricao.dispose();
    _local.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final agora = _store.agora;
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateUtils.dateOnly(agora),
      lastDate: agora.add(const Duration(days: 365)),
    );
    if (escolhida != null && mounted) setState(() => _data = escolhida);
  }

  void _publicar() {
    final obrigatorios = [_titulo, _descricao, _local];
    if (obrigatorios.any((campo) => campo.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha título, descrição e local.')),
      );
      return;
    }
    _store.publicarAviso(
      categoria: _categoria,
      titulo: _titulo.text.trim(),
      data: DateUtils.dateOnly(_data),
      horario: _horario.text.trim(),
      descricao: _descricao.text.trim(),
      local: _local.text.trim(),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Publicando como ${_store.perfilAtivo.rotulo}',
          style: AppText.caption,
        ),
        const SizedBox(height: 12),
        if (!_portaria) ...[
          DropdownButtonFormField<CategoriaAviso>(
            initialValue: _categoria,
            decoration: decoracaoCampo('Categoria'),
            items: CategoriaAviso.values
                .where((c) => c != CategoriaAviso.portaria)
                .map((c) => DropdownMenuItem(value: c, child: Text(c.rotulo)))
                .toList(),
            onChanged: (v) => setState(() => _categoria = v ?? _categoria),
          ),
          const SizedBox(height: 12),
        ],
        TextField(controller: _titulo, decoration: decoracaoCampo('Título')),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _escolherData,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text('Data: ${formatarData(_data)}'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _horario,
          decoration: decoracaoCampo('Horário (opcional)'),
        ),
        const SizedBox(height: 12),
        TextField(controller: _local, decoration: decoracaoCampo('Local')),
        const SizedBox(height: 12),
        TextField(
          controller: _descricao,
          maxLines: 4,
          decoration: decoracaoCampo('Descrição'),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Publicar aviso', onPressed: _publicar),
      ],
    );
  }
}
