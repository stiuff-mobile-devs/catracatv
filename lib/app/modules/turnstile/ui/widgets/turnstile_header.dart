import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/ui/widgets/restaurant_photo.dart';
import 'package:catracatv/app/ui/widgets/tv_clock.dart';
import 'package:flutter/material.dart';

/// Foto pequena do RU, como ícone, o nome e a hora.
class TurnstileHeader extends StatelessWidget {
  const TurnstileHeader({super.key, required this.area});

  final Area area;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: SizedBox.square(
            dimension: 96,
            child: RestaurantPhoto(area.id, small: true),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Text(
            area.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 32),
        const TvClock(),
      ],
    );
  }
}
