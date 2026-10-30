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
        final agora = store.agora;
        final recentes = store.entregas.reversed.toList();
        final aguardadas = recentes.where((e) => e.aguardada(agora)).toList();
        final historico = recentes.where((e) => !e.aguardada(agora)).toList();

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
              'Entrega Segura de demonstração: a portaria não recebe estes dados.',
            ),
            const SizedBox(height: 14),
            if (store.entregas.isEmpty)
              const ListaVazia('Nenhuma entrega cadastrada nesta sessão.'),
            if (aguardadas.isNotEmpty) ...[
              const Text('Entregas aguardadas', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...aguardadas.map((e) => _EntregaItem(e, agora)),
            ],
            if (historico.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Histórico', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...historico.map((e) => _EntregaItem(e, agora)),
            ],
          ],
        );
      },
    );
  }
}

class _EntregaItem extends StatelessWidget {
  const _EntregaItem(this.entrega, this.agora);

  final Entrega entrega;
  final DateTime agora;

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
          '${entrega.statusEm(agora).rotulo} · ${formatarDataEHora(entrega.criadaEm)}',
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
