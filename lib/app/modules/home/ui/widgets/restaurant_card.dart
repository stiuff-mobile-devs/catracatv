import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/widgets/tv_focusable.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';

/// Cartão de um restaurante. Com [wide], a foto fica ao lado do nome.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.area,
    required this.wide,
    required this.autofocus,
    required this.onPressed,
  });

  final Area area;
  final bool wide;
  final bool autofocus;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final children = [
      Expanded(flex: wide ? 2 : 3, child: _Photo(area.id)),
      Expanded(
        flex: wide ? 3 : 1,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              area.name,
              textAlign: TextAlign.center,
              maxLines: wide ? 3 : 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ];
    return TvFocusable(
      autofocus: autofocus,
      onPressed: onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.areaId);

  /// Foto de cada restaurante, pelo id no SCTM. Os outros usam o logo da UFF.
  static const _photos = {
    4: 'gragoata',
    9: 'praia_vermelha',
    12: 'veterinaria',
    13: 'huap',
    14: 'reitoria',
  };

  final int areaId;

  @override
  Widget build(BuildContext context) {
    final photo = _photos[areaId];
    if (photo == null) {
      return const ColoredBox(
        color: AppColors.darkBlue,
        child: Center(child: UffLogo(width: 160)),
      );
    }
    return Image.asset(
      'assets/restaurants/$photo.jpg',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
  }
}
