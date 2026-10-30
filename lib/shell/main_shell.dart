import 'dart:async';

import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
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

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  final _store = AppStore.instance;
  late final Timer _relogio;
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Mantém validade de códigos e expirações atualizadas com o app aberto.
    _relogio = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _store.atualizarHorario(),
    );
  }

  @override
  void dispose() {
    _relogio.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _store.atualizarHorario();
  }

  @override
  Widget build(BuildContext context) {
    // Fora do Início, o botão voltar do Android retorna para ele.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => Column(
            children: [
              SisconHeader(
                usuario: _store.usuario,
                foto: _store.fotoPerfil,
                saudacao: _index == 0
                    ? '${saudacaoPara(_store.agora)}, ${_store.primeiroNome}.'
                    : null,
                subtitulo: 'Seu condomínio, mais perto de você.',
                temAlertas: _store.temAlertas,
                onNotificacoes: () =>
                    Navigator.pushNamed(context, AppRoutes.notificacoes),
              ),
              Expanded(
                child: IndexedStack(
                  index: _index,
                  children: [
                    InicioPage(onNavigate: _go),
                    AvisosPage(),
                    FinancasPage(),
                    ReservasPage(),
                    MaisPage(),
                  ],
                ),
              ),
            ],
          ),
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
      ),
    );
  }
}
