import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class PagamentoDetalhePage extends StatelessWidget {
  const PagamentoDetalhePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final pagamento = AppStore.instance.pagamentoPorId(id);
    if (pagamento == null) return const ItemNaoEncontrado();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(mesEAno(pagamento.referencia), style: AppText.pageTitle),
        const SizedBox(height: 20),
        LinhaDeDetalhe('Valor', formatarMoeda(pagamento.valorCentavos)),
        LinhaDeDetalhe('Data informada', formatarData(pagamento.pagoEm)),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () => mostrarIntegracaoFutura(
            context,
            titulo: 'Comprovante',
            mensagem: 'O comprovante depende de integração com a administradora e com o banco. Nenhum comprovante é gerado nesta versão.',
          ),
          icon: const Icon(Icons.download_outlined),
          label: const Text('Baixar comprovante'),
        ),
        const SizedBox(height: 16),
        const FaixaDemonstrativa(
          'Registro de exemplo. Esta tela não é um comprovante e não confirma nenhum pagamento real.',
        ),
      ],
    );
  }
}
