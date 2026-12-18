import 'package:flutter/material.dart';

import '../../app/app_colors.dart';

class AppRingArt extends StatelessWidget {
  final double size;
  final Brightness? brightness;
  const AppRingArt({super.key, this.size = 108, this.brightness});
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Theme.of(context).extension<AppGradients>()!.warm,
      ),
      child: Center(
        child: Container(
          width: size * .68,
          height: size * .68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors(brightness ?? Theme.of(context).brightness)
                .background,
            border: Border.all(width: size * .04, color: ink),
          ),
        ),
      ),
    ),
  );
}
