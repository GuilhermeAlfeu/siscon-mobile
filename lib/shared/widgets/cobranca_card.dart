import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Cartão em degradê com a cobrança em aberto.
/// Usado no Início (resumido) e em Finanças ([detalhado] mostra a composição).
class CobrancaCard extends StatelessWidget {
  const CobrancaCard({
    super.key,
    required this.cobranca,
    this.detalhado = false,
  });

  final Cobranca cobranca;
  final bool detalhado;

  @override
  Widget build(BuildContext context) {
    final agora = AppStore.instance.agora;
    final dias = cobranca.diasParaVencer(agora);
    final vencida = cobranca.vencida(agora);
    final progresso = ((cobranca.cicloDias - dias) / cobranca.cicloDias).clamp(
      0.0,
      1.0,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x401D4ED8),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Círculos decorativos
            Positioned(
              right: -34,
              top: -34,
              child: _Bubble(size: 130, opacity: 0.10),
            ),
            Positioned(
              right: 50,
              bottom: -56,
              child: _Bubble(size: 110, opacity: 0.07),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cobranca.titulo,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xE6FFFFFF),
                          ),
                        ),
                      ),
                      vencida
                          ? const StatusBadge('Vencida', tone: BadgeTone.accent)
                          : const StatusBadge(
                              'Em aberto',
                              tone: BadgeTone.warning,
                            ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatarMoeda(cobranca.valorCentavos),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Color(0xCCFFFFFF),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          detalhado
                              ? 'Vencimento em ${dataPorExtenso(cobranca.vencimento)}'
                              : 'Vence em ${dataCurta(cobranca.vencimento)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xE6FFFFFF),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progresso,
                      minHeight: 6,
                      backgroundColor: const Color(0x33FFFFFF),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    prazoDeVencimento(dias),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xCCFFFFFF),
                    ),
                  ),
                  if (detalhado) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0x33FFFFFF)),
                    const SizedBox(height: 14),
                    for (final item in cobranca.itens)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.descricao,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ),
                            Text(
                              formatarMoeda(item.valorCentavos),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Ver detalhes da cobrança',
                    icon: Icons.receipt_long_outlined,
                    color: AppColors.accent,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.cobrancaDetalhe,
                      arguments: cobranca.id,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}
