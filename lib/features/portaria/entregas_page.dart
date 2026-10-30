import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class EntregasPage extends StatelessWidget {
  const EntregasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final recentes = store.entregas.reversed.toList();
        final aguardando = recentes.where(
          (e) => e.status == StatusEntrega.aguardando,
        );
        final historico = recentes.where(
          (e) => e.status != StatusEntrega.aguardando,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.novaEntrega),
              icon: const Icon(Icons.add),
              label: const Text('Nova entrega'),
            ),
            const SizedBox(height: 14),
            const FaixaDemonstrativa(
              'Registro de demonstração: a portaria ainda não recebe estes dados.',
            ),
            const SizedBox(height: 14),
            if (store.entregas.isEmpty)
              const ListaVazia('Nenhuma entrega registrada nesta sessão.'),
            if (aguardando.isNotEmpty) ...[
              const Text('Aguardando', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...aguardando.map(_EntregaItem.new),
            ],
            if (historico.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Histórico', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...historico.map(_EntregaItem.new),
            ],
          ],
        );
      },
    );
  }
}

/// Listas não mostram o código, nem sinalizam o seu valor.
class _EntregaItem extends StatelessWidget {
  const _EntregaItem(this.entrega);

  final Entrega entrega;

  @override
  Widget build(BuildContext context) {
    return MaisPanel(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.delivery_dining_outlined,
          color: AppColors.primary,
        ),
        title: Text(entrega.titulo),
        subtitle: Text(
          '${entrega.status.rotulo} · ${formatarDataEHora(entrega.criadaEm)}',
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.entregaDetalhe,
          arguments: entrega.id,
        ),
      ),
    );
  }
}
