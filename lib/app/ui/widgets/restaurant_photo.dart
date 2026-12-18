import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';

/// Foto de um restaurante, pelo id da área no SCTM. Os outros usam o logo da
/// UFF.
class RestaurantPhoto extends StatelessWidget {
  const RestaurantPhoto(this.areaId, {super.key, this.small = false});

  static const _photos = {
    4: 'gragoata',
    9: 'praia_vermelha',
    12: 'veterinaria',
    13: 'huap',
    14: 'reitoria',
  };

  final int areaId;

  /// Em tamanho de ícone: carrega a foto reduzida, para poupar memória.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final photo = _photos[areaId];
    if (photo == null) {
      return ColoredBox(
        color: AppColors.darkBlue,
        child: Center(child: UffLogo(width: small ? 64 : 160)),
      );
    }
    return Image.asset(
      'assets/restaurants/$photo.jpg',
      fit: BoxFit.cover,
      cacheWidth: small ? 256 : null,
      excludeFromSemantics: true,
    );
  }
}
