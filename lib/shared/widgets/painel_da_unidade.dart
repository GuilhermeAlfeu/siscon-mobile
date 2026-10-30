import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Mostra onde o morador está cadastrado. Lista todas as unidades para já
/// comportar quem tiver mais de uma; a troca ainda não existe.
void mostrarPainelDaUnidade(BuildContext context, Usuario usuario) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final unidade in usuario.unidades) _CartaoDaUnidade(unidade),
          ],
        ),
      ),
    ),
  );
}

class _CartaoDaUnidade extends StatelessWidget {
  const _CartaoDaUnidade(this.unidade);

  final Unidade unidade;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleIcon(Icons.apartment_outlined, size: 64),
        const SizedBox(height: 12),
        Text(
          unidade.condominio,
          textAlign: TextAlign.center,
          style: AppText.sectionTitle,
        ),
        const SizedBox(height: 2),
        const Text('Sua unidade cadastrada', style: AppText.caption),
        const SizedBox(height: 16),
        SisconCard(
          child: Row(
            children: [
              Expanded(child: _Destaque('Bloco', unidade.bloco)),
              const SizedBox(width: 12),
              Expanded(child: _Destaque('Apartamento', unidade.apartamento)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Destaque extends StatelessWidget {
  const _Destaque(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(rotulo, style: AppText.caption),
          const SizedBox(height: 4),
          Text(
            valor,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
