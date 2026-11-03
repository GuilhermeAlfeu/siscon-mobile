import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/cobranca_card.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class FinancasPage extends StatelessWidget {
  const FinancasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final pagamentos = store.pagamentos;
    final cobranca = store.cobrancaAtual;
    final emAberto = store.cobrancasEmAberto.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Título + selo
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(child: Text('Finanças', style: AppText.pageTitle)),
            if (emAberto > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: StatusBadge(
                  '$emAberto em aberto',
                  tone: BadgeTone.warning,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Acompanhe suas cobranças e pagamentos do condomínio.',
          style: AppText.body,
        ),
        const SizedBox(height: 20),

        // Cobrança em aberto (com composição)
        if (cobranca != null) ...[
          CobrancaCard(cobranca: cobranca, detalhado: true),
          const SizedBox(height: 28),
        ],

        // Histórico
        Row(
          children: [
            const Expanded(
              child: Text(
                'Histórico de pagamentos',
                style: AppText.sectionTitle,
              ),
            ),
            InkWell(
              onTap: () => mostrarIntegracaoFutura(
                context,
                titulo: 'Filtro por ano',
                mensagem: 'Consultar outros anos depende da integração com a administradora.',
              ),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '2026',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SisconCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < pagamentos.length; i++) ...[
                _PagamentoTile(pagamento: pagamentos[i]),
                if (i < pagamentos.length - 1)
                  const Divider(height: 1, indent: 64),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () => mostrarIntegracaoFutura(
              context,
              titulo: 'Histórico completo',
              mensagem: 'O histórico completo depende da integração com a administradora.',
            ),
            child: const Text('Ver todos os pagamentos', style: AppText.link),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Histórico de exemplo. Toque em um pagamento para ver os detalhes.',
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.prestacaoContas),
            icon: const Icon(Icons.bar_chart_outlined),
            label: const Text('Prestação de contas'),
          ),
        ),
        const HelpFooter(),
      ],
    );
  }
}

class _PagamentoTile extends StatelessWidget {
  const _PagamentoTile({required this.pagamento});

  final Pagamento pagamento;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.pagamentoDetalhe,
        arguments: pagamento.id,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 19,
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mesEAno(pagamento.referencia), style: AppText.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    'Pago em ${dataCurta(pagamento.pagoEm)} ${pagamento.pagoEm.year}',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatarMoeda(pagamento.valorCentavos),
                  style: AppText.cardTitle,
                ),
                const SizedBox(height: 2),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 13,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Pago',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.successDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
