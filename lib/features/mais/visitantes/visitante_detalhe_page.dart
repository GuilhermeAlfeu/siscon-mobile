import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Pede confirmação e cancela a autorização neste aparelho.
Future<void> cancelarAutorizacao(BuildContext context, Visitante item) async {
  final confirmado = await confirmarAcao(
    context,
    titulo: 'Cancelar autorização',
    mensagem:
        'Cancelar a autorização de ${item.nome}? O cancelamento fica apenas neste aparelho; a portaria não é informada.',
    acao: 'Cancelar autorização',
  );
  if (confirmado) AppStore.instance.cancelarVisitante(item);
}

class VisitanteDetalhePage extends StatelessWidget {
  const VisitanteDetalhePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final item = store.visitantePorId(id);
        if (item == null) return const ItemNaoEncontrado();
        final agora = store.agora;
        final podeCancelar = item.podeCancelar(agora);

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(item.nome, style: AppText.pageTitle),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                item.situacao(agora),
                tone: podeCancelar ? BadgeTone.success : BadgeTone.warning,
              ),
            ),
            const SizedBox(height: 20),
            LinhaDeDetalhe('Data da visita', formatarData(item.dataDaVisita)),
            if (item.documento.isNotEmpty)
              LinhaDeDetalhe('Documento', item.documento),
            if (item.observacao.isNotEmpty)
              LinhaDeDetalhe('Observação', item.observacao),
            const SizedBox(height: 4),
            if (podeCancelar)
              OutlinedButton.icon(
                onPressed: () => cancelarAutorizacao(context, item),
                icon: const Icon(Icons.block_outlined),
                label: const Text('Cancelar autorização'),
              ),
            const SizedBox(height: 16),
            const FaixaDemonstrativa(
              'Autorização de demonstração. Não há comunicação com a portaria.',
            ),
          ],
        );
      },
    );
  }
}
