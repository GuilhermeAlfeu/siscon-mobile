import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/shared/widgets/avatar_usuario.dart';
import 'package:siscon_mobile/shared/widgets/painel_da_unidade.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Cabeçalho em degradê: condomínio, unidade e iniciais do morador.
/// Se [saudacao] for informada (aba Início), mostra também a saudação e o sino.
class SisconHeader extends StatelessWidget {
  const SisconHeader({
    super.key,
    required this.usuario,
    this.foto,
    this.saudacao,
    this.subtitulo,
    this.temAlertas = false,
    this.onNotificacoes,
  });

  final Usuario usuario;
  final Uint8List? foto;
  final String? saudacao;
  final String? subtitulo;

  /// Mostra o ponto coral no sino.
  final bool temAlertas;
  final VoidCallback? onNotificacoes;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 22),
        decoration: const BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleIcon(
                    Icons.apartment_outlined,
                    size: 42,
                    color: Colors.white,
                    background: Color(0x33FFFFFF),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => mostrarPainelDaUnidade(context, usuario),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  usuario.condominio,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                                color: Color(0xCCFFFFFF),
                              ),
                            ],
                          ),
                          Text(
                            usuario.unidade,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xCCFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: 'Abrir Meu Perfil',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.perfil),
                      child: AvatarUsuario(
                        iniciais: usuario.iniciais,
                        foto: foto,
                      ),
                    ),
                  ),
                ],
              ),
              if (saudacao != null) ...[
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            saudacao!,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          if (subtitulo != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitulo!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xE6FFFFFF),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onNotificacoes,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Color(0x33FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none,
                              size: 22,
                              color: Colors.white,
                            ),
                            if (temAlertas)
                              const Positioned(
                                top: 10,
                                right: 12,
                                child: SizedBox(
                                  width: 9,
                                  height: 9,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
