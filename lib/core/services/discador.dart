import 'package:url_launcher/url_launcher.dart';

abstract interface class Discador {
  /// Abre o telefone do aparelho; devolve false se não for possível.
  Future<bool> ligar(String telefone);
}

class DiscadorDoAparelho implements Discador {
  @override
  Future<bool> ligar(String telefone) async {
    final numero = telefone.replaceAll(RegExp(r'\D'), '');
    try {
      return await launchUrl(Uri(scheme: 'tel', path: numero));
    } on Exception {
      return false;
    }
  }
}
