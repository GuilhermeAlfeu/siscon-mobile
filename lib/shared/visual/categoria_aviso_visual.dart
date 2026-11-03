import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/models/models.dart';

/// Aparência de cada categoria; os modelos não dependem de cores ou ícones.
extension CategoriaAvisoVisual on CategoriaAviso {
  Color get cor => switch (this) {
    CategoriaAviso.manutencao => AppColors.orange,
    CategoriaAviso.reuniao => AppColors.purple,
    CategoriaAviso.areasComuns => AppColors.success,
    CategoriaAviso.portaria => AppColors.primary,
  };

  Color get corSoft => switch (this) {
    CategoriaAviso.manutencao => AppColors.orangeSoft,
    CategoriaAviso.reuniao => AppColors.purpleSoft,
    CategoriaAviso.areasComuns => AppColors.successSoft,
    CategoriaAviso.portaria => AppColors.primarySoft,
  };

  IconData get iconeDoLocal => switch (this) {
    CategoriaAviso.manutencao => Icons.water_drop_outlined,
    _ => Icons.place_outlined,
  };
}
