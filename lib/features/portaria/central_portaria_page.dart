import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomendas_page.dart';
import 'package:siscon_mobile/features/mais/visitantes/visitantes_page.dart';
import 'package:siscon_mobile/features/portaria/entregas_page.dart';

/// Reúne as telas de encomendas, visitantes e entregas em abas internas.
class CentralPortariaPage extends StatelessWidget {
  const CentralPortariaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Encomendas'),
              Tab(text: 'Visitantes'),
              Tab(text: 'Entregas'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [EncomendasPage(), VisitantesPage(), EntregasPage()],
            ),
          ),
        ],
      ),
    );
  }
}
