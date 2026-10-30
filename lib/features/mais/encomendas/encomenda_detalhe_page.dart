import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

String _dataEHora(DateTime momento) =>
    '${formatarData(momento)} às ${formatarHora(TimeOfDay.fromDateTime(momento))}';

/// Pede confirmação e registra a retirada neste aparelho.
Future<void> registrarRetirada(BuildContext context, Encomenda item) async {
  final confirmado = await confirmarAcao(
    context,
    titulo: 'Registrar retirada',
    mensagem:
        'Confirma que retirou "${item.titulo}"? O registro fica apenas neste aparelho; a portaria não é informada.',
    acao: 'Registrar',
  );
  if (confirmado) AppStore.instance.marcarRetirada(item);
}

class EncomendaDetalhePage extends StatelessWidget {
  const EncomendaDetalhePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final item = store.encomendaPorId(id);
        if (item == null) return const ItemNaoEncontrado();
        final pendente = item.status == StatusEncomenda.pendente;
        final retiradaEm = item.retiradaEm;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(item.titulo, style: AppText.pageTitle),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                item.status.rotulo,
                tone: pendente ? BadgeTone.warning : BadgeTone.success,
              ),
            ),
            const SizedBox(height: 20),
            LinhaDeDetalhe('Local de retirada', item.local),
            LinhaDeDetalhe('Recebida em', _dataEHora(item.recebidaEm)),
            if (retiradaEm != null)
              LinhaDeDetalhe('Retirada em', _dataEHora(retiradaEm)),
            const SizedBox(height: 4),
            if (pendente)
              PrimaryButton(
                label: 'Registrar retirada',
                icon: Icons.check_circle_outline,
                onPressed: () => registrarRetirada(context, item),
              ),
            const SizedBox(height: 16),
            const FaixaDemonstrativa(
              'Dados de demonstração. Não há comunicação com a portaria.',
            ),
          ],
        );
      },
    );
  }
}
