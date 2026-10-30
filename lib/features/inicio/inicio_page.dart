import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/visual/categoria_aviso_visual.dart';
import 'package:siscon_mobile/shared/widgets/cobranca_card.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key, required this.onNavigate});

  /// Troca de aba no shell (1 = Avisos, 2 = Finanças, 3 = Reservas).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final reserva = store.proximaReserva;
    final solicitacao = store.ultimaSolicitacao;
    final cobranca = store.cobrancaAtual;
    final comunicados = store.comunicados;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Cobrança em aberto
        if (cobranca != null) ...[
          CobrancaCard(cobranca: cobranca),
          const SizedBox(height: 24),
        ],

        // Atalhos
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickAction(
              icon: Icons.receipt_long_outlined,
              label: 'Pagamentos',
              color: AppColors.primary,
              soft: AppColors.primarySoft,
              onTap: () => onNavigate(2),
            ),
            _QuickAction(
              icon: Icons.event_available_outlined,
              label: 'Reservar',
              color: AppColors.purple,
              soft: AppColors.purpleSoft,
              onTap: () => onNavigate(3),
            ),
            _QuickAction(
              icon: Icons.chat_bubble_outline,
              label: 'Solicitações',
              color: AppColors.orange,
              soft: AppColors.orangeSoft,
              onTap: () => Navigator.pushNamed(context, AppRoutes.manutencao),
            ),
            _QuickAction(
              icon: Icons.meeting_room_outlined,
              label: 'Portaria',
              color: AppColors.success,
              soft: AppColors.successSoft,
              onTap: () => _abrirPortaria(context),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Avisos
        SectionHeader(
          title: 'No seu condomínio',
          actionLabel: 'Ver avisos',
          onAction: () => onNavigate(1),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < comunicados.length; i++) ...[
          _ComunicadoTile(
            aviso: comunicados[i],
            agora: store.agora,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.avisoDetalhe,
              arguments: comunicados[i].id,
            ),
          ),
          if (i < comunicados.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
        ],
        const SizedBox(height: 28),

        // Próxima reserva
        SectionHeader(
          title: 'Sua próxima reserva',
          actionIcon: Icons.north_east,
          onAction: () => onNavigate(3),
        ),
        const SizedBox(height: 12),
        SisconCard(
          onTap: () => onNavigate(3),
          child: Row(
            children: [
              if (reserva == null)
                const CircleIcon(
                  Icons.event_available_outlined,
                  size: 48,
                  color: AppColors.purple,
                  background: AppColors.purpleSoft,
                )
              else
                DateBox(
                  month: mesAbreviado(reserva.data),
                  day: formatarDia(reserva.data),
                  color: AppColors.purple,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: reserva == null
                    ? const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nenhuma reserva agendada',
                            style: AppText.cardTitle,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Escolha um espaço para reservar.',
                            style: AppText.caption,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reserva.espaco, style: AppText.cardTitle),
                          const SizedBox(height: 2),
                          Text(
                            '${formatarDiaMes(reserva.data)} · ${formatarIntervalo(reserva.inicio, reserva.fim)}',
                            style: AppText.caption,
                          ),
                          const SizedBox(height: 6),
                          const StatusBadge(
                            'Demonstração',
                            tone: BadgeTone.success,
                          ),
                        ],
                      ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Solicitação mais recente
        if (solicitacao != null)
          SisconCard(
            color: AppColors.orangeSoft,
            borderColor: AppColors.orangeSoft,
            onTap: () => Navigator.pushNamed(context, AppRoutes.manutencao),
            child: Row(
              children: [
                const CircleIcon(
                  Icons.build_outlined,
                  color: AppColors.orange,
                  background: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        solicitacao.status == StatusSolicitacao.emAtendimento
                            ? 'Sua solicitação está em atendimento'
                            : 'Sua solicitação foi aberta',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textStrong,
                        ),
                      ),
                      Text(
                        '${solicitacao.categoria} · ${solicitacao.titulo}',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),

        const HelpFooter(),
      ],
    );
  }

  void _abrirPortaria(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Portaria', style: AppText.sectionTitle),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Encomendas'),
                onTap: () {
                  Navigator.pop(sheet);
                  Navigator.pushNamed(context, AppRoutes.encomendas);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.people_outline,
                  color: AppColors.primary,
                ),
                title: const Text('Visitantes'),
                onTap: () {
                  Navigator.pop(sheet);
                  Navigator.pushNamed(context, AppRoutes.visitantes);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Flexible: até 76 px, encolhendo em telas estreitas.
    return Flexible(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 26, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textStrong,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComunicadoTile extends StatelessWidget {
  const _ComunicadoTile({
    required this.aviso,
    required this.agora,
    required this.onTap,
  });

  final Aviso aviso;
  final DateTime agora;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleIcon(
            Icons.campaign_outlined,
            size: 40,
            color: aviso.categoria.cor,
            background: aviso.categoria.corSoft,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${aviso.origem} · ${momentoDaPublicacao(aviso.publicadoEm, agora)}',
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    if (AppStore.instance.avisoNaoLido(aviso)) const NewDot(),
                  ],
                ),
                const SizedBox(height: 2),
                Text(aviso.titulo, style: AppText.cardTitle),
                const SizedBox(height: 2),
                Text(aviso.resumo ?? '', style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
