import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class MaisPage extends StatelessWidget {
  const MaisPage({super.key});

  void _confirmarSaida(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text(
          'A autenticação ainda não foi integrada. Esta ação estará disponível quando houver login.',
        ),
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
    final usuario = AppStore.instance.usuario;

    void abrir(String rota) => Navigator.pushNamed(context, rota);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Mais', style: AppText.pageTitle),
        const SizedBox(height: 4),
        const Text(
          'Serviços e configurações do seu condomínio.',
          style: AppText.body,
        ),
        const SizedBox(height: 18),
        MaisPanel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.primarySoft,
              child: Icon(Icons.person_outline, color: AppColors.primary),
            ),
            title: Text(usuario.nome, style: AppText.cardTitle),
            subtitle: Text('${usuario.condominio} · ${usuario.unidade}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => abrir(AppRoutes.perfil),
          ),
        ),
        const SizedBox(height: 22),
        const Text('Serviços do condomínio', style: AppText.sectionTitle),
        const SizedBox(height: 10),
        MaisMenuItem(
          icon: Icons.meeting_room_outlined,
          title: 'Central da Portaria',
          subtitle: 'Encomendas, visitantes e entregas',
          onTap: () => abrir(AppRoutes.portaria),
        ),
        MaisMenuItem(
          icon: Icons.inventory_2_outlined,
          title: 'Encomendas',
          subtitle: 'Acompanhe suas entregas',
          onTap: () => abrir(AppRoutes.encomendas),
        ),
        MaisMenuItem(
          icon: Icons.people_outline,
          title: 'Visitantes',
          subtitle: 'Gerencie autorizações de entrada',
          onTap: () => abrir(AppRoutes.visitantes),
        ),
        MaisMenuItem(
          icon: Icons.build_outlined,
          title: 'Manutenção',
          subtitle: 'Solicitações e acompanhamento',
          onTap: () => abrir(AppRoutes.manutencao),
        ),
        MaisMenuItem(
          icon: Icons.chat_bubble_outline,
          title: 'Fale com a administração',
          subtitle: 'Envie mensagens',
          onTap: () => abrir(AppRoutes.mensagens),
        ),
        MaisMenuItem(
          icon: Icons.description_outlined,
          title: 'Documentos',
          subtitle: 'Regimentos, atas e arquivos',
          onTap: () => abrir(AppRoutes.documentos),
        ),
        MaisMenuItem(
          icon: Icons.phone_outlined,
          title: 'Contatos úteis',
          subtitle: 'Portaria, administração e emergências',
          onTap: () => abrir(AppRoutes.contatos),
        ),
        MaisMenuItem(
          icon: Icons.search_outlined,
          title: 'Achados e perdidos',
          subtitle: 'Itens encontrados no condomínio',
          onTap: () => abrir(AppRoutes.achados),
        ),
        MaisMenuItem(
          icon: Icons.bar_chart_outlined,
          title: 'Prestação de contas',
          subtitle: 'Receitas e despesas do condomínio',
          onTap: () => abrir(AppRoutes.prestacaoContas),
        ),
        const SizedBox(height: 18),
        const Text('Preferências', style: AppText.sectionTitle),
        const SizedBox(height: 10),
        MaisMenuItem(
          icon: Icons.notifications_none,
          title: 'Notificações',
          subtitle: 'Gerencie seus alertas',
          onTap: () => abrir(AppRoutes.notificacoes),
        ),
        MaisMenuItem(
          icon: Icons.settings_outlined,
          title: 'Configurações',
          subtitle: 'Preferências e segurança',
          onTap: () => abrir(AppRoutes.configuracoes),
        ),
        MaisMenuItem(
          icon: Icons.help_outline,
          title: 'Ajuda e suporte',
          subtitle: 'Perguntas frequentes',
          onTap: () => abrir(AppRoutes.ajuda),
        ),
        const SizedBox(height: 18),
        const Text('Perfil de acesso', style: AppText.sectionTitle),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final perfil in PerfilDeAcesso.values)
              ChoiceChip(
                label: Text(perfil.rotulo),
                selected: perfil == AppStore.instance.perfilAtivo,
                onSelected: (_) => AppStore.instance.escolherPerfil(perfil),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const FaixaDemonstrativa(
          'Ainda não há login: esta troca só demonstra o que cada perfil faz e não é controle de acesso.',
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _confirmarSaida(context),
          icon: const Icon(Icons.logout, color: Colors.red),
          label: const Text(
            'Sair da conta',
            style: TextStyle(color: Colors.red),
          ),
        ),
        const Center(
          child: Text('SISCON • Versão demonstrativa', style: AppText.caption),
        ),
      ],
    );
  }
}
