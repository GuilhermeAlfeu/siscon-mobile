import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class NovaEntregaPage extends StatefulWidget {
  const NovaEntregaPage({super.key});

  @override
  State<NovaEntregaPage> createState() => _NovaEntregaPageState();
}

class _NovaEntregaPageState extends State<NovaEntregaPage> {
  final _store = AppStore.instance;
  final _estabelecimento = TextEditingController();
  final _observacoes = TextEditingController();
  TipoEntrega _tipo = TipoEntrega.comida;
  late LocalDeRecebimento _local = _locais.first;
  DateTime? _previsao;

  List<LocalDeRecebimento> get _locais =>
      _store.regrasDeRecebimento.modalidade.locais.toList();

  @override
  void dispose() {
    _estabelecimento.dispose();
    _observacoes.dispose();
    super.dispose();
  }

  Future<void> _escolherPrevisao() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_store.agora),
      helpText: 'Previsão de chegada',
    );
    if (hora == null || !mounted) return;
    final agora = _store.agora;
    final hoje = DateTime(
      agora.year,
      agora.month,
      agora.day,
      hora.hour,
      hora.minute,
    );
    // Um horário já passado só pode ser do dia seguinte.
    setState(
      () => _previsao = hoje.isBefore(agora)
          ? DateTime(
              agora.year,
              agora.month,
              agora.day + 1,
              hora.hour,
              hora.minute,
            )
          : hoje,
    );
  }

  void _salvar() {
    final entrega = _store.cadastrarEntrega(
      tipo: _tipo,
      local: _local,
      estabelecimento: _estabelecimento.text.trim(),
      previsao: _previsao,
      observacoes: _observacoes.text.trim(),
    );
    if (entrega == null) return;
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.entregaDetalhe,
      arguments: entrega.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final previsao = _previsao;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Entrega Segura', style: AppText.sectionTitle),
        const SizedBox(height: 6),
        const Text(
          'Informe que está aguardando um pedido. Depois do cadastro, o app mostra um código demonstrativo.',
          style: AppText.body,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<TipoEntrega>(
          initialValue: _tipo,
          decoration: decoracaoCampo('Tipo'),
          items: TipoEntrega.values
              .map((t) => DropdownMenuItem(value: t, child: Text(t.rotulo)))
              .toList(),
          onChanged: (v) => setState(() => _tipo = v ?? _tipo),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _estabelecimento,
          decoration: decoracaoCampo('Estabelecimento (opcional)'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _escolherPrevisao,
          icon: const Icon(Icons.schedule),
          label: Text(
            previsao == null
                ? 'Previsão de chegada (opcional)'
                : 'Previsão: ${formatarDataEHora(previsao)}',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<LocalDeRecebimento>(
          initialValue: _local,
          isExpanded: true,
          decoration: decoracaoCampo('Local de recebimento'),
          items: _locais
              .map(
                (l) => DropdownMenuItem(
                  value: l,
                  child: Text(l.rotulo, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _local = v ?? _local),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _observacoes,
          maxLines: 3,
          decoration: decoracaoCampo('Observações (opcional)'),
        ),
        const SizedBox(height: 16),
        LinhaDeDetalhe(
          'Regra do condomínio',
          _store.regrasDeRecebimento.modalidade.descricao,
        ),
        const FaixaDemonstrativa(
          'A liberação de acesso depende das regras e da identificação adotadas pela portaria. O código nunca libera a entrada. Não use códigos de aplicativos de entrega como autorização.',
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Cadastrar entrega', onPressed: _salvar),
      ],
    );
  }
}
