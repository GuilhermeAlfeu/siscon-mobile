import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/visual/categoria_aviso_visual.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

const _tituloDaLista = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w700,
  color: AppColors.textStrong,
);

class AvisosPage extends StatefulWidget {
  const AvisosPage({super.key});

  @override
  State<AvisosPage> createState() => _AvisosPageState();
}

class _AvisosPageState extends State<AvisosPage> {
  bool _somenteNaoLidos = false;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final agora = store.agora;
    final todos = store.avisos;
    final naoLidos = todos.where(store.avisoNaoLido).toList();
    final exibidos = _somenteNaoLidos ? naoLidos : todos;
    final proximos = exibidos.where((a) => !a.encerrado(agora)).toList()
      ..sort((a, b) => a.data.compareTo(b.data));
    final encerrados = exibidos.where((a) => a.encerrado(agora)).toList()
      ..sort((a, b) => b.data.compareTo(a.data));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Título + selo
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(child: Text('Avisos', style: AppText.pageTitle)),
            if (naoLidos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: StatusBadge(
                  naoLidos.length == 1 ? '1 novo' : '${naoLidos.length} novos',
                  tone: BadgeTone.accent,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Fique por dentro do que vai acontecer no seu condomínio.',
          style: AppText.body,
        ),
        const SizedBox(height: 16),

        // Filtros
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              label: 'Todos · ${todos.length}',
              selected: !_somenteNaoLidos,
              onTap: () => setState(() => _somenteNaoLidos = false),
            ),
            _FilterChip(
              label: 'Não lidos · ${naoLidos.length}',
              selected: _somenteNaoLidos,
              onTap: () => setState(() => _somenteNaoLidos = true),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Seção
        Row(
          children: [
            const Expanded(
              child: Text('Próximos acontecimentos', style: _tituloDaLista),
            ),
            Text(mesEAno(agora), style: AppText.caption),
          ],
        ),
        const SizedBox(height: 12),

        if (proximos.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                _somenteNaoLidos && exibidos.isEmpty
                    ? 'Nenhum aviso não lido.'
                    : 'Nenhum acontecimento próximo.',
                style: AppText.body,
              ),
            ),
          ),
        for (final aviso in proximos) ...[
          _AvisoCard(aviso: aviso, agora: agora),
          const SizedBox(height: 12),
        ],

        if (encerrados.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Encerrados', style: _tituloDaLista),
          const SizedBox(height: 12),
          for (final aviso in encerrados) ...[
            _AvisoCard(aviso: aviso, agora: agora),
            const SizedBox(height: 12),
          ],
        ],

        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Comunicados da administração do condomínio',
            style: AppText.caption,
          ),
        ),
        const HelpFooter(),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvisoCard extends StatelessWidget {
  const _AvisoCard({required this.aviso, required this.agora});

  final Aviso aviso;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final destaque = aviso.destaque && !aviso.encerrado(agora);

    return Material(
      color: destaque ? aviso.categoria.corSoft : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: destaque
              ? aviso.categoria.cor.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.avisoDetalhe,
          arguments: aviso.id,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Faixa colorida da categoria
              Container(width: 6, color: aviso.categoria.cor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: destaque
                                  ? Colors.white
                                  : aviso.categoria.corSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              aviso.categoria.rotulo,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: aviso.categoria.cor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (AppStore.instance.avisoNaoLido(aviso))
                            const NewDot(),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(aviso.titulo, style: AppText.itemTitle),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          DateBox(
                            month: mesAbreviado(aviso.data),
                            day: formatarDia(aviso.data),
                            color: aviso.categoria.cor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  diaDaSemana(aviso.data),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textStrong,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(aviso.horario, style: AppText.caption),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(aviso.descricao, style: AppText.body),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            aviso.categoria.iconeDoLocal,
                            size: 16,
                            color: aviso.categoria.cor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              aviso.local,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textStrong,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
