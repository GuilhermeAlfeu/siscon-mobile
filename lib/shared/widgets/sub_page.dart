import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';

/// Tela interna com barra superior e botão de voltar.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo), backgroundColor: AppColors.surface),
      body: SafeArea(child: child),
    );
  }
}
