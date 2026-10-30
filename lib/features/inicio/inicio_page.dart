import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/mock_data.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/models.dart';
import 'package:siscon_mobile/shared/widgets/cobranca_card.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key, required this.onNavigate});

  /// Troca de aba no shell (1 = Avisos, 2 = Finanças, 3 = Reservas).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final futuras = AppStore.instance.reservas.where((r) => !r.data.isBefore(DateUtils.dateOnly(DateTime.now()))).toList()..sort((a, b) => a.data.compareTo(b.data));
    final proximaLocal = futuras.isEmpty ? null : futuras.first;
    final reserva = MockData.proximaReserva;
    final solicitacao = MockData.solicitacao;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Cobrança em aberto
        CobrancaCard(cobranca: MockData.cobranca),
        const SizedBox(height: 24),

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
              onTap: () => showSoon(context),
            ),
            _QuickAction(
              icon: Icons.meeting_room_outlined,
              label: 'Portaria',
              color: AppColors.success,
              soft: AppColors.successSoft,
              onTap: () => showSoon(context),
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
        for (var i = 0; i < MockData.comunicados.length; i++) ...[
          _ComunicadoTile(comunicado: MockData.comunicados[i]),
          if (i < MockData.comunicados.length - 1)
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
              DateBox(
                month: proximaLocal == null ? reserva.mes : '${proximaLocal.data.month}',
                day: proximaLocal == null ? reserva.dia : '${proximaLocal.data.day}',
                color: AppColors.purple,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(proximaLocal?.espaco ?? reserva.local, style: AppText.cardTitle),
                    const SizedBox(height: 2),
                    Text(proximaLocal == null ? '${reserva.quando} · Exemplo' : '${proximaLocal.data.day}/${proximaLocal.data.month} · ${proximaLocal.inicio.format(context)} às ${proximaLocal.fim.format(context)}', style: AppText.caption),
                    const SizedBox(height: 6),
                    StatusBadge(proximaLocal == null ? 'Exemplo' : 'Demonstração', tone: BadgeTone.success),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Solicitação em atendimento
        SisconCard(
          color: AppColors.orangeSoft,
          borderColor: AppColors.orangeSoft,
          onTap: () => showSoon(context),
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
                      solicitacao.titulo,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textStrong,
                      ),
                    ),
                    Text(solicitacao.detalhe, style: AppText.caption),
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
    return InkWell(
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
    );
  }
}

class _ComunicadoTile extends StatelessWidget {
  const _ComunicadoTile({required this.comunicado});

  final Comunicado comunicado;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showSoon(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleIcon(
            Icons.campaign_outlined,
            size: 40,
            color: comunicado.cor,
            background: comunicado.corSoft,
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
                        '${comunicado.origem} · ${comunicado.quando}',
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    if (comunicado.novo) const NewDot(),
                  ],
                ),
                const SizedBox(height: 2),
                Text(comunicado.titulo, style: AppText.cardTitle),
                const SizedBox(height: 2),
                Text(comunicado.resumo, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
