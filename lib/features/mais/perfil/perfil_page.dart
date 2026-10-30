import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/perfil/foto_perfil_acoes.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/avatar_usuario.dart';

/// Foto, nome e unidade: acompanha o `AppStore` sem recriar o formulário.
class _CabecalhoDoPerfil extends StatelessWidget {
  const _CabecalhoDoPerfil();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Column(
        children: [
          Semantics(
            button: true,
            label: 'Alterar foto de perfil',
            child: GestureDetector(
              onTap: () => gerenciarFotoPerfil(context),
              child: Stack(
                children: [
                  AvatarUsuario(
                    iniciais: store.iniciais,
                    foto: store.fotoPerfil,
                    tamanho: 112,
                    fundo: AppColors.primarySoft,
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.accent,
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            store.nome,
            textAlign: TextAlign.center,
            style: AppText.sectionTitle,
          ),
          const SizedBox(height: 2),
          Text(
            store.usuario.unidade,
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
        ],
      ),
    );
  }
}

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _store = AppStore.instance;
  late final _nome = TextEditingController(text: _store.nome);
  late final _telefone = TextEditingController(text: _store.telefone);
  late final _email = TextEditingController(text: _store.email);
  final _chave = GlobalKey<FormState>();

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_chave.currentState!.validate()) return;
    _store.atualizarPerfil(
      _nome.text.trim(),
      _telefone.text.trim(),
      _email.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil atualizado nesta sessão.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _CabecalhoDoPerfil(),
        const SizedBox(height: 24),
        Text(
          'Condomínio: ${_store.usuario.condominio}',
          style: AppText.cardTitle,
        ),
        Text('Unidade: ${_store.usuario.unidade}', style: AppText.body),
        const SizedBox(height: 20),
        Form(
          key: _chave,
          child: Column(
            children: [
              TextFormField(
                controller: _nome,
                decoration: decoracaoCampo('Nome completo'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Informe seu nome' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _telefone,
                keyboardType: TextInputType.phone,
                decoration: decoracaoCampo('Telefone'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: decoracaoCampo('E-mail'),
                validator: (v) => v != null && v.isNotEmpty && !v.contains('@')
                    ? 'E-mail inválido'
                    : null,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _salvar,
                child: const Text('Salvar alterações'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
