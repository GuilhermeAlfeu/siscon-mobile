import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class ConfiguracoesPage extends StatelessWidget {
  const ConfiguracoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        MaisPanel(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Modo escuro'),
            value: store.modoEscuro,
            onChanged: store.alternarModoEscuro,
          ),
        ),
        MaisMenuItem(
          icon: Icons.person_outline,
          title: 'Dados cadastrais',
          subtitle: 'Editar nome e contato',
          onTap: () => Navigator.pushNamed(context, AppRoutes.perfil),
        ),
        MaisMenuItem(
          icon: Icons.notifications_none,
          title: 'Notificações',
          subtitle: 'Preferências de alertas',
          onTap: () => Navigator.pushNamed(context, AppRoutes.notificacoes),
        ),
        const MaisPanel(
          child: ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Segurança'),
            subtitle: Text(
              'Alteração de senha disponível após integração do login.',
            ),
          ),
        ),
      ],
    );
  }
}
