import 'package:flutter/material.dart';

import 'package:siscon_mobile/data/mock_data.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/avisos/avisos_page.dart';
import 'package:siscon_mobile/features/financas/financas_page.dart';
import 'package:siscon_mobile/features/inicio/inicio_page.dart';
import 'package:siscon_mobile/features/reservas/reservas_page.dart';
import 'package:siscon_mobile/shared/widgets/app_header.dart';
import 'package:siscon_mobile/features/mais/mais_page.dart';

/// Estrutura principal: cabeçalho + conteúdo da aba + navegação inferior.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final usuario = MockData.usuario;

    return Scaffold(
      body: Column(
        children: [
          SisconHeader(
            usuario: usuario,
            saudacao: _index == 0 ? 'Bom dia, ${usuario.nome}.' : null,
            subtitulo: 'Seu condomínio, mais perto de você.',
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: AppStore.instance,
              builder: (context, _) => IndexedStack(
              index: _index,
              children: [
                InicioPage(onNavigate: _go),
                const AvisosPage(),
                const FinancasPage(),
                const ReservasPage(),
                const MaisPage(),
              ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Avisos',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Finanças',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Reservas',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu),
            selectedIcon: Icon(Icons.menu_open),
            label: 'Mais',
          ),
        ],
      ),
    );
  }
}
//