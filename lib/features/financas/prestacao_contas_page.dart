import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class PrestacaoContasPage extends StatefulWidget {
  const PrestacaoContasPage({super.key});

  @override
  State<PrestacaoContasPage> createState() => _PrestacaoContasPageState();
}

class _PrestacaoContasPageState extends State<PrestacaoContasPage> {
  final _store = AppStore.instance;
  DateTime? _mesEscolhido;

  Future<void> _remover(Lancamento lancamento) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Remover lançamento',
      mensagem: 'Remover "${lancamento.descricao}"?',
      acao: 'Remover',
    );
    if (confirmado) _store.removerLancamento(lancamento);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final meses = _store.mesesDasContas;
        final podeGerenciar = Permissoes.gerenciarContas(_store.perfilAtivo);
        final mes = meses.contains(_mesEscolhido)
            ? _mesEscolhido
            : meses.firstOrNull;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (podeGerenciar) ...[
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _NovoLancamentoDialog(mes: mes),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Novo lançamento'),
              ),
              const SizedBox(height: 14),
            ],
            if (mes == null)
              const ListaVazia('Nenhum lançamento registrado.')
            else ...[
              Wrap(
                spacing: 8,
                children: [
                  for (final opcao in meses)
                    ChoiceChip(
                      label: Text(mesEAno(opcao)),
                      selected: opcao == mes,
                      onSelected: (_) => setState(() => _mesEscolhido = opcao),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _Resumo(mes: mes),
              const SizedBox(height: 18),
              const Text('Lançamentos', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ..._store
                  .lancamentosDe(mes)
                  .map(
                    (lancamento) => MaisPanel(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(lancamento.descricao),
                        subtitle: Text(lancamento.tipo.rotulo),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatarMoeda(lancamento.valorCentavos),
                              style: AppText.cardTitle,
                            ),
                            if (podeGerenciar)
                              IconButton(
                                tooltip: 'Remover lançamento',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _remover(lancamento),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
            const SizedBox(height: 8),
            const FaixaDemonstrativa(
              'Valores de demonstração, sem ligação com a contabilidade do condomínio.',
            ),
          ],
        );
      },
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.mes});

  final DateTime mes;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final receitas = store.totalDe(mes, TipoLancamento.receita);
    final despesas = store.totalDe(mes, TipoLancamento.despesa);
    final saldo = receitas - despesas;
    final maior = receitas > despesas ? receitas : despesas;

    return SisconCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Barra('Receitas', receitas, maior, AppColors.success),
          const SizedBox(height: 12),
          _Barra('Despesas', despesas, maior, AppColors.accent),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(child: Text('Saldo', style: AppText.cardTitle)),
              Text(
                saldo < 0 ? '- ${formatarMoeda(-saldo)}' : formatarMoeda(saldo),
                style: AppText.cardTitle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra(this.rotulo, this.valor, this.maior, this.cor);

  final String rotulo;
  final int valor;
  final int maior;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(rotulo, style: AppText.body)),
            Text(formatarMoeda(valor), style: AppText.cardTitle),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: maior == 0 ? 0 : valor / maior,
            minHeight: 8,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(cor),
          ),
        ),
      ],
    );
  }
}

class _NovoLancamentoDialog extends StatefulWidget {
  const _NovoLancamentoDialog({required this.mes});

  final DateTime? mes;

  @override
  State<_NovoLancamentoDialog> createState() => _NovoLancamentoDialogState();
}

class _NovoLancamentoDialogState extends State<_NovoLancamentoDialog> {
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  TipoLancamento _tipo = TipoLancamento.despesa;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  void _salvar() {
    final store = AppStore.instance;
    final centavos = centavosDeTexto(_valor.text);
    if (_descricao.text.trim().isEmpty || centavos == null || centavos <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe descrição e um valor válido.')),
      );
      return;
    }
    store.adicionarLancamento(
      descricao: _descricao.text.trim(),
      tipo: _tipo,
      valorCentavos: centavos,
      mes: widget.mes ?? store.agora,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo lançamento'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<TipoLancamento>(
              initialValue: _tipo,
              decoration: decoracaoCampo('Tipo'),
              items: TipoLancamento.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.rotulo)))
                  .toList(),
              onChanged: (v) => setState(() => _tipo = v ?? _tipo),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              decoration: decoracaoCampo('Descrição'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valor,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: decoracaoCampo('Valor (R\$)'),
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
