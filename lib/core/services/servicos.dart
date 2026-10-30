import 'package:siscon_mobile/core/services/foto_perfil_storage.dart';
import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';

/// Serviços do aparelho, substituíveis nos testes.
abstract final class Servicos {
  static FotoPerfilStorage fotoPerfil = FotoPerfilLocal();
  static SeletorDeImagem seletorDeImagem = SeletorDaGaleria();
}
