import 'package:siscon_mobile/core/services/discador.dart';
import 'package:siscon_mobile/core/services/estado_local_storage.dart';
import 'package:siscon_mobile/core/services/foto_perfil_storage.dart';
import 'package:siscon_mobile/core/services/seletor_de_imagem.dart';

/// Serviços do aparelho, substituíveis nos testes.
abstract final class Servicos {
  static FotoPerfilStorage fotoPerfil = FotoPerfilLocal();
  static SeletorDeImagem seletorDeImagem = SeletorDaGaleria();
  static EstadoLocalStorage estadoLocal = EstadoLocalEmArquivo();
  static Discador discador = DiscadorDoAparelho();
}
