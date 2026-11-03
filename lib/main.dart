import 'package:flutter/material.dart';

import 'package:siscon_mobile/app.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/data/repositories/mock_siscon_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStore.instance.carregar(MockSisconRepository());
  await AppStore.instance.restaurarEstadoSalvo();
  runApp(const SisconApp());
}
