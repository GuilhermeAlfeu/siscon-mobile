import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/campo_de_foto.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class NovoAchadoPage extends StatefulWidget {
  const NovoAchadoPage({super.key});

  @override
  State<NovoAchadoPage> createState() => _NovoAchadoPageState();
}

class _NovoAchadoPageState extends State<NovoAchadoPage> {
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  Uint8List? _foto;

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _salvar() {
    if (_nome.text.trim().isEmpty || _descricao.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe nome e descrição.')),
      );
      return;
    }
    AppStore.instance.registrarAchado(
      nome: _nome.text.trim(),
      descricao: _descricao.text.trim(),
      foto: _foto,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(controller: _nome, decoration: decoracaoCampo('Nome')),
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
        const SizedBox(height: 16),
        PrimaryButton(label: 'Registrar item', onPressed: _salvar),
      ],
    );
  }
}
