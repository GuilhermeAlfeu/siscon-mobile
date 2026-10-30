import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomenda_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class EncomendasPage extends StatelessWidget {
  const EncomendasPage({super.key});

  Widget _item(BuildContext context, Encomenda item) {
    return MaisPanel(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.inventory_2_outlined,
          color: AppColors.primary,
        ),
        title: Text(item.titulo),
        subtitle: Text(
          'Recebida em ${formatarData(item.recebidaEm)} · ${item.local}\n${item.status.rotulo}',
        ),
        isThreeLine: true,
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.encomendaDetalhe,
          arguments: item.id,
        ),
        trailing: item.status == StatusEncomenda.pendente
            ? TextButton(
                onPressed: () => registrarRetirada(context, item),
                child: const Text('Marcar retirada'),
              )
            : const Icon(Icons.check_circle_outline, color: AppColors.success),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pendentes = store.encomendas.where(
          (e) => e.status == StatusEncomenda.pendente,
        );
        final retiradas = store.encomendas.where(
          (e) => e.status == StatusEncomenda.retirada,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Suas entregas', style: AppText.sectionTitle),
            const SizedBox(height: 12),
            ...pendentes.map((item) => _item(context, item)),
            if (retiradas.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Histórico', style: AppText.sectionTitle),
              const SizedBox(height: 12),
              ...retiradas.map((item) => _item(context, item)),
            ],
            const SizedBox(height: 16),
            PainelDeSimulacao(
              explicacao: 'Na vida real, quem registra encomendas é a portaria. Este botão só demonstra a chegada de uma encomenda.',
              acoes: [
                OutlinedButton(
                  onPressed: store.simularNovaEncomenda,
                  child: const Text('Simular nova encomenda'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
