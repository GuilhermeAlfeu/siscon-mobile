import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:siscon_mobile/core/navigation/app_router.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/shell/main_shell.dart';

class SisconApp extends StatelessWidget {
  const SisconApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Siscon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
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
