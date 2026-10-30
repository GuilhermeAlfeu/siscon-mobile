import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class NotificacoesPage extends StatelessWidget {
  const NotificacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
