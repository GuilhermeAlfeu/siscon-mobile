import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class CobrancaDetalhePage extends StatelessWidget {
  const CobrancaDetalhePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final cobranca = store.cobrancaPorId(id);
    if (cobranca == null) return const ItemNaoEncontrado();
    final agora = store.agora;
    final vencida = cobranca.vencida(agora);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(cobranca.titulo, style: AppText.sectionTitle),
        const SizedBox(height: 8),
        Text(formatarMoeda(cobranca.valorCentavos), style: AppText.pageTitle),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: vencida
              ? const StatusBadge('Vencida', tone: BadgeTone.accent)
              : const StatusBadge('Em aberto', tone: BadgeTone.warning),
        ),
        const SizedBox(height: 20),
        LinhaDeDetalhe('Vencimento', dataPorExtenso(cobranca.vencimento)),
        LinhaDeDetalhe(
          'Situação',
          prazoDeVencimento(cobranca.diasParaVencer(agora)),
        ),
        const SizedBox(height: 8),
        const Text('Composição', style: AppText.sectionTitle),
        const SizedBox(height: 10),
        SisconCard(
          child: Column(
            children: [
              for (final item in cobranca.itens)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(item.descricao, style: AppText.body),
                      ),
                      Text(
                        formatarMoeda(item.valorCentavos),
                        style: AppText.cardTitle,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => mostrarIntegracaoFutura(
            context,
            titulo: 'Boleto',
            mensagem: 'O boleto depende de integração com a administradora e com o banco. Nenhum boleto é gerado nesta versão.',
          ),
          icon: const Icon(Icons.description_outlined),
          label: const Text('Ver boleto'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => mostrarIntegracaoFutura(
            context,
            titulo: 'Pagamento',
            mensagem: 'O pagamento pelo app depende de integração bancária. Nenhum pagamento é realizado ou registrado nesta versão.',
          ),
          icon: const Icon(Icons.payments_outlined),
          label: const Text('Pagar'),
        ),
        const SizedBox(height: 16),
        const FaixaDemonstrativa(
          'Cobrança de demonstração. Não pague nem use estes dados como referência.',
        ),
      ],
    );
  }
}
