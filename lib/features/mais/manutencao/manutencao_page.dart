import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/manutencao/nova_solicitacao_dialog.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class ManutencaoPage extends StatefulWidget {
  const ManutencaoPage({super.key});

  @override
  State<ManutencaoPage> createState() => _ManutencaoPageState();
}

class _ManutencaoPageState extends State<ManutencaoPage> {
  final _store = AppStore.instance;

  Future<void> _adicionar() async {
    final nova = await showDialog<Solicitacao>(
      context: context,
      builder: (_) => const NovaSolicitacaoDialog(),
    );
    if (nova != null) _store.adicionarSolicitacao(nova);
  }

  void _verDetalhes(Solicitacao item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.titulo),
        content: Text(
          'Categoria: ${item.categoria}\nStatus: ${item.status.rotulo}\n\n${item.descricao}\n\nO andamento real depende da administração.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: _adicionar,
            icon: const Icon(Icons.add),
            label: const Text('Nova solicitação'),
          ),
          const SizedBox(height: 14),
          if (_store.solicitacoes.isEmpty)
            const ListaVazia('Nenhuma solicitação cadastrada nesta sessão.'),
          ..._store.solicitacoes.map(
            (item) => MaisPanel(
              child: ListTile(
                title: Text(item.titulo),
                subtitle: Text(
                  '${item.categoria} · ${item.status.rotulo}\n${item.descricao}',
                ),
                isThreeLine: true,
                onTap: () => _verDetalhes(item),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
