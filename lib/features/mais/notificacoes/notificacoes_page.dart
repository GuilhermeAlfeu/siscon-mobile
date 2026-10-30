import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class NotificacoesPage extends StatelessWidget {
  const NotificacoesPage({super.key});

  IconData _icone(TipoAlerta tipo) => switch (tipo) {
    TipoAlerta.aviso => Icons.campaign_outlined,
    TipoAlerta.encomenda => Icons.inventory_2_outlined,
    TipoAlerta.entrega => Icons.delivery_dining_outlined,
    TipoAlerta.financeiro => Icons.account_balance_wallet_outlined,
  };

  void _abrir(BuildContext context, Alerta alerta) {
    final rota = switch (alerta.tipo) {
      TipoAlerta.aviso => AppRoutes.avisoDetalhe,
      TipoAlerta.encomenda => AppRoutes.encomendaDetalhe,
      TipoAlerta.entrega => AppRoutes.entregaDetalhe,
      TipoAlerta.financeiro => AppRoutes.cobrancaDetalhe,
    };
    AppStore.instance.marcarAlertaVisto(alerta);
    Navigator.pushNamed(context, rota, arguments: alerta.itemId);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Alertas recentes', style: AppText.sectionTitle),
          const SizedBox(height: 10),
          if (store.alertas.isEmpty)
            const ListaVazia('Nenhum alerta no momento.'),
          ...store.alertas.map(
            (alerta) => MaisPanel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_icone(alerta.tipo), color: AppColors.primary),
                title: Text(alerta.titulo, style: AppText.cardTitle),
                subtitle: Text(alerta.detalhe, style: AppText.caption),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                ),
                onTap: () => _abrir(context, alerta),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Preferências de alertas', style: AppText.sectionTitle),
          const SizedBox(height: 6),
          const Text(
            'Preferências locais, sem notificações push ativas.',
            style: AppText.body,
          ),
          const SizedBox(height: 14),
          ...store.preferencias.entries.map(
            (e) => MaisPanel(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.key),
                value: e.value,
                onChanged: (v) => store.alternarPreferencia(e.key, v),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
