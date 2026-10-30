import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/mock_data.dart';
import 'package:siscon_mobile/data/models.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class AvisosPage extends StatefulWidget {
  const AvisosPage({super.key});

  @override
  State<AvisosPage> createState() => _AvisosPageState();
}

class _AvisosPageState extends State<AvisosPage> {
  bool _somenteNaoLidos = false;

  @override
  Widget build(BuildContext context) {
    final todos = MockData.avisos;
    final naoLidos = todos.where((a) => a.novo).toList();
    final exibidos = _somenteNaoLidos ? naoLidos : todos;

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
        Row(
          children: [
            _FilterChip(
              label: 'Todos · ${todos.length}',
              selected: !_somenteNaoLidos,
              onTap: () => setState(() => _somenteNaoLidos = false),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Não lidos · ${naoLidos.length}',
              selected: _somenteNaoLidos,
              onTap: () => setState(() => _somenteNaoLidos = true),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Seção
        const Row(
          children: [
            Expanded(
              child: Text(
                'Próximos acontecimentos',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textStrong,
                ),
              ),
            ),
            Text('Outubro 2026', style: AppText.caption),
          ],
        ),
        const SizedBox(height: 12),

        if (exibidos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text('Nenhum aviso não lido.', style: AppText.body),
            ),
          ),
        for (final aviso in exibidos) ...[
          _AvisoCard(aviso: aviso),
          const SizedBox(height: 12),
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
  const _AvisoCard({required this.aviso});

  final Aviso aviso;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aviso.destaque ? aviso.corSoft : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: aviso.destaque
              ? aviso.cor.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: () => showSoon(context),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Faixa colorida da categoria
              Container(width: 6, color: aviso.cor),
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
                              color: aviso.destaque
                                  ? Colors.white
                                  : aviso.corSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              aviso.categoria,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: aviso.cor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (aviso.novo) const NewDot(),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(aviso.titulo, style: AppText.itemTitle),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          DateBox(
                            month: aviso.mes,
                            day: aviso.dia,
                            color: aviso.cor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  aviso.diaSemana,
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
                          Icon(aviso.localIcon, size: 16, color: aviso.cor),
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
