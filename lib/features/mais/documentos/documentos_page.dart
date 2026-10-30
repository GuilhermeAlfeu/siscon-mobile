import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class DocumentosPage extends StatelessWidget {
  const DocumentosPage({super.key});

  static const _documentos = [
    'Regimento interno',
    'Convenção do condomínio',
    'Atas de assembleia',
    'Outros documentos',
  ];

  void _abrir(BuildContext context, String documento) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(documento),
        content: const Text('Nenhum documento oficial foi anexado ainda.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Biblioteca do condomínio', style: AppText.sectionTitle),
        const SizedBox(height: 6),
        const Text(
          'Documentos ilustrativos; os arquivos oficiais serão disponibilizados pela administração.',
          style: AppText.body,
        ),
        const SizedBox(height: 16),
        for (final documento in _documentos)
          MaisPanel(
            child: ListTile(
              leading: const Icon(
                Icons.picture_as_pdf_outlined,
                color: AppColors.primary,
              ),
              title: Text(documento),
              subtitle: const Text('Arquivo ainda não disponibilizado'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _abrir(context, documento),
            ),
          ),
      ],
    );
  }
}
