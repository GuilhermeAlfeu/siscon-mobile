import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/services/servicos.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class ContatosPage extends StatelessWidget {
  const ContatosPage({super.key});

  Future<void> _ligar(BuildContext context, Contato contato) async {
    final conseguiu = await Servicos.discador.ligar(contato.telefone);
    if (!conseguiu && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o telefone.')),
      );
    }
  }

  Future<void> _remover(BuildContext context, Contato contato) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Remover contato',
      mensagem: 'Remover ${contato.nome} da lista?',
      acao: 'Remover',
    );
    if (confirmado) AppStore.instance.removerContato(contato);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final podeGerenciar = Permissoes.gerenciarContatos(store.perfilAtivo);

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (podeGerenciar) ...[
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _NovoContatoDialog(),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Novo contato'),
              ),
              const SizedBox(height: 14),
            ],
            if (store.contatos.isEmpty)
              const ListaVazia('Nenhum contato cadastrado.'),
            ...store.contatos.map(
              (contato) => MaisPanel(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(contato.nome, style: AppText.cardTitle),
                  subtitle: Text(
                    contato.descricao.isEmpty
                        ? contato.telefone
                        : '${contato.telefone} · ${contato.descricao}',
                    style: AppText.caption,
                  ),
                  trailing: podeGerenciar
                      ? IconButton(
                          tooltip: 'Remover contato',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remover(context, contato),
                        )
                      : const Icon(Icons.call, color: AppColors.primary),
                  onTap: () => _ligar(context, contato),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NovoContatoDialog extends StatefulWidget {
  const _NovoContatoDialog();

  @override
  State<_NovoContatoDialog> createState() => _NovoContatoDialogState();
}

class _NovoContatoDialogState extends State<_NovoContatoDialog> {
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _descricao = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _salvar() {
    if (_nome.text.trim().isEmpty || _telefone.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Informe nome e telefone.')));
      return;
    }
    AppStore.instance.adicionarContato(
      nome: _nome.text.trim(),
      telefone: _telefone.text.trim(),
      descricao: _descricao.text.trim(),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo contato'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nome, decoration: decoracaoCampo('Nome')),
            const SizedBox(height: 12),
            TextField(
              controller: _telefone,
              keyboardType: TextInputType.phone,
              decoration: decoracaoCampo('Telefone'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              decoration: decoracaoCampo('Descrição (opcional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Salvar')),
      ],
    );
  }
}
