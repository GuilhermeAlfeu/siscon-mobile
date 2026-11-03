import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:siscon_mobile/core/navigation/app_router.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shell/main_shell.dart';

class SisconApp extends StatefulWidget {
  const SisconApp({super.key});

  @override
  State<SisconApp> createState() => _SisconAppState();
}

class _SisconAppState extends State<SisconApp> {
  final _store = AppStore.instance;
  late bool _escuro = _store.modoEscuro;

  @override
  void initState() {
    super.initState();
    _store.addListener(_acompanharModo);
  }

  @override
  void dispose() {
    _store.removeListener(_acompanharModo);
    super.dispose();
  }

  void _acompanharModo() {
    if (_store.modoEscuro != _escuro) {
      setState(() => _escuro = _store.modoEscuro);
    }
  }

  @override
  Widget build(BuildContext context) {
    CorTematica.escuro = _escuro;

    // As cores são constantes; trocar a chave redesenha tudo no novo modo.
    return MaterialApp(
      key: ValueKey(_escuro),
      title: 'SISCON',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.atual,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShell(),
      onGenerateRoute: AppRouter.gerarRota,
    );
  }
}
