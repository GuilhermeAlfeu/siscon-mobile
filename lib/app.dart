import 'package:flutter/material.dart';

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
      home: const MainShell(),
    );
  }
}
