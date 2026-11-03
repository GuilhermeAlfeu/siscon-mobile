import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class EntregaDetalhePage extends StatelessWidget {
  const EntregaDetalhePage({super.key, required this.id});

  final String id;

  Future<void> _cancelar(BuildContext context, Entrega entrega) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Cancelar entrega',
      mensagem: 'Cancelar este registro? O código informado será descartado. O cancelamento fica apenas neste aparelho.',
      acao: 'Cancelar entrega',
    );
    if (confirmado) AppStore.instance.cancelarEntrega(entrega);
  }

  Future<void> _confirmar(BuildContext context, Entrega entrega) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Confirmar recebimento',
      mensagem: 'Confirme apenas depois de conferir o pedido. O código não autoriza a entrada de ninguém.',
      acao: 'Confirmar',
    );
    if (confirmado) AppStore.instance.confirmarRecebimento(entrega);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final entrega = store.entregaPorId(id);
        if (entrega == null) return const ItemNaoEncontrado();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(entrega.titulo, style: AppText.pageTitle),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                entrega.status.rotulo,
                tone: _tom(entrega.status),
              ),
            ),
            const SizedBox(height: 16),
            LinhaDeDetalhe(
              'Entrega para',
              '${entrega.unidade.condominio} · ${entrega.unidade.descricao}',
            ),
            LinhaDeDetalhe(
              'Registrada em',
              formatarDataEHora(entrega.criadaEm),
            ),
            if (entrega.observacao.isNotEmpty)
              LinhaDeDetalhe('Observação', entrega.observacao),
            if (entrega.codigoPara(store.perfilAtivo) != null) ...[
              _CodigoOculto(entrega: entrega),
              const SizedBox(height: 12),
            ],
            if (store.podeConfirmarEntrega(entrega))
              PrimaryButton(
                label: 'Confirmar recebimento',
                icon: Icons.check_circle_outline,
                onPressed: () => _confirmar(context, entrega),
              ),
            if (store.podeCancelarEntrega(entrega))
              OutlinedButton.icon(
                onPressed: () => _cancelar(context, entrega),
                icon: const Icon(Icons.close),
                label: const Text('Cancelar entrega'),
              ),
            const SizedBox(height: 16),
            const Text('Histórico', style: AppText.sectionTitle),
            const SizedBox(height: 10),
            for (final evento in entrega.historico)
              LinhaDeDetalhe(formatarDataEHora(evento.data), evento.descricao),
            const SizedBox(height: 4),
            const FaixaDemonstrativa(
              'Registro de demonstração: sem login, a confirmação só existe no perfil Portaria deste aparelho, sem comunicação com uma portaria real.',
            ),
          ],
        );
      },
    );
  }

  BadgeTone _tom(StatusEntrega status) => switch (status) {
    StatusEntrega.aguardando => BadgeTone.warning,
    StatusEntrega.recebida => BadgeTone.success,
    StatusEntrega.cancelada => BadgeTone.accent,
  };
}

/// O código só aparece depois de uma ação explícita do morador, e voltar a
/// esta tela o esconde de novo.
class _CodigoOculto extends StatefulWidget {
  const _CodigoOculto({required this.entrega});

  final Entrega entrega;

  @override
  State<_CodigoOculto> createState() => _CodigoOcultoState();
}

class _CodigoOcultoState extends State<_CodigoOculto> {
  bool _visivel = false;

  Future<void> _remover() async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Remover código',
      mensagem:
          'Apagar o código desta entrega? O registro continua aguardando.',
      acao: 'Remover',
    );
    if (confirmado) AppStore.instance.removerCodigoDaEntrega(widget.entrega);
  }

  @override
  Widget build(BuildContext context) {
    final perfil = AppStore.instance.perfilAtivo;
    final codigo = widget.entrega.codigoPara(perfil);

    return SisconCard(
      color: AppColors.primarySoft,
      borderColor: AppColors.primarySoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Código do aplicativo', style: AppText.caption),
          const SizedBox(height: 4),
          Text(
            _visivel ? codigo ?? '' : '••••••',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _visivel = !_visivel),
                icon: Icon(
                  _visivel
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                label: Text(_visivel ? 'Ocultar código' : 'Mostrar código'),
              ),
              if (perfil == PerfilDeAcesso.morador)
                TextButton.icon(
                  onPressed: _remover,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remover código'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
