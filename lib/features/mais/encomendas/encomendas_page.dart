import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomenda_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class EncomendasPage extends StatelessWidget {
  const EncomendasPage({super.key});

  Widget _item(BuildContext context, Encomenda item) {
    return MaisPanel(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.inventory_2_outlined,
          color: AppColors.primary,
        ),
        title: Text(item.titulo),
        subtitle: Text(
          'Recebida em ${formatarData(item.recebidaEm)} · ${item.local}\n${item.status.rotulo}',
        ),
        isThreeLine: true,
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.encomendaDetalhe,
          arguments: item.id,
        ),
        trailing: item.status == StatusEncomenda.pendente
            ? TextButton(
                onPressed: () => registrarRetirada(context, item),
                child: const Text('Marcar retirada'),
              )
            : const Icon(Icons.check_circle_outline, color: AppColors.success),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pendentes = store.encomendas.where(
          (e) => e.status == StatusEncomenda.pendente,
        );
        final retiradas = store.encomendas.where(
          (e) => e.status == StatusEncomenda.retirada,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (Permissoes.registrarEncomendas(store.perfilAtivo)) ...[
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _NovaEncomendaDialog(),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Registrar encomenda'),
              ),
              const SizedBox(height: 14),
            ],
            const Text('Suas entregas', style: AppText.sectionTitle),
            const SizedBox(height: 12),
            ...pendentes.map((item) => _item(context, item)),
            if (retiradas.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Histórico', style: AppText.sectionTitle),
              const SizedBox(height: 12),
              ...retiradas.map((item) => _item(context, item)),
            ],
          ],
        );
      },
    );
  }
}

class _NovaEncomendaDialog extends StatefulWidget {
  const _NovaEncomendaDialog();

  @override
  State<_NovaEncomendaDialog> createState() => _NovaEncomendaDialogState();
}

class _NovaEncomendaDialogState extends State<_NovaEncomendaDialog> {
  final _titulo = TextEditingController();

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  void _salvar() {
    if (_titulo.text.trim().isEmpty) return;
    AppStore.instance.registrarEncomenda(_titulo.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar encomenda'),
      content: TextField(
        controller: _titulo,
        decoration: decoracaoCampo('Descrição da encomenda'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Registrar')),
      ],
    );
  }
}
