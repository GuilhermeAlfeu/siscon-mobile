import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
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
  final _codigo = TextEditingController();
  final _observacao = TextEditingController();
  TipoEntrega _tipo = TipoEntrega.comida;

  @override
  void dispose() {
    _estabelecimento.dispose();
    _codigo.dispose();
    _observacao.dispose();
    super.dispose();
  }

  void _registrar() {
    final entrega = _store.registrarEntrega(
      tipo: _tipo,
      estabelecimento: _estabelecimento.text.trim(),
      codigo: _codigo.text.trim(),
      observacao: _observacao.text.trim(),
    );
    if (entrega == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Entrega registrada.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _store.usuario;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        LinhaDeDetalhe(
          'Entrega para',
          '${usuario.condominio} · ${usuario.unidade}',
        ),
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
          decoration: decoracaoCampo(
            'Aplicativo ou estabelecimento (opcional)',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _codigo,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9a-zA-Z-]')),
            LengthLimitingTextInputFormatter(32),
          ],
          decoration: decoracaoCampo(
            'Código de entrega do aplicativo (opcional)',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _observacao,
          maxLines: 2,
          decoration: decoracaoCampo('Observação (opcional)'),
        ),
        const SizedBox(height: 16),
        const FaixaDemonstrativa(
          'Registro de demonstração: a portaria ainda não recebe estes dados. O código é do aplicativo de entrega e não autoriza a entrada de ninguém.',
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Registrar entrega', onPressed: _registrar),
        const SizedBox(height: 8),
        Text(
          _store.regrasDeRecebimento.modalidade.descricao,
          textAlign: TextAlign.center,
          style: AppText.caption,
        ),
      ],
    );
  }
}
