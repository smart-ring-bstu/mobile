import 'package:flutter/material.dart';

const ink = Color(0xff1a1944);

class AppColors {
  const AppColors(this.brightness);
  final Brightness brightness;
  bool get dark => brightness == Brightness.dark;
  static AppColors of(BuildContext context) =>
      AppColors(Theme.of(context).brightness);
  Color get background =>
      dark ? const Color(0xff171625) : const Color(0xffFFF9F2);
  Color get surface => dark ? const Color(0xff242337) : const Color(0xffFFFFFF);
  Color get surfaceAlt =>
      dark ? const Color(0xff2E2C42) : const Color(0xffF0E2D2);
  Color get primary => dark ? const Color(0xffEFA6B6) : const Color(0xff88495E);
  Color get primarySoft =>
      dark ? const Color(0xff513746) : const Color(0xffF6DCE1);
  Color get secondary =>
      dark ? const Color(0xff9ABFB7) : const Color(0xff9ABFB7);
  Color get rose => dark ? const Color(0xffE39FAE) : const Color(0xffDA8B9B);
  Color get peach => dark ? const Color(0xffF1CEA6) : const Color(0xffF1CEA6);
  Color get textPrimary =>
      dark ? const Color(0xffFFF7EE) : const Color(0xff1A1944);
  Color get textSecondary =>
      dark ? const Color(0xffB9B6CC) : const Color(0xff6B6A85);
  Color get success => dark ? const Color(0xff6FC79B) : const Color(0xff3F8F6B);
  Color get warning => dark ? const Color(0xffE7B45C) : const Color(0xffC98A2E);
  Color get error => dark ? const Color(0xffEF8B93) : const Color(0xffB3454F);

  List<Color> get avatars => [rose, secondary, peach];
}

abstract final class AppSpacing {
  static const double page = 18, section = 22, card = 16, gap = 12;
}

class AppGradients extends ThemeExtension<AppGradients> {
  const AppGradients({required this.warm, required this.fresh});
  final LinearGradient warm, fresh;
  factory AppGradients.from(AppColors c) {
    LinearGradient diagonal(Color start, Color end) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [start, end],
    );
    return AppGradients(
      warm: diagonal(c.rose, c.peach),
      fresh: diagonal(c.secondary, const Color(0xfff0e2d2)),
    );
  }
  @override
  AppGradients copyWith({LinearGradient? warm, LinearGradient? fresh}) =>
      AppGradients(warm: warm ?? this.warm, fresh: fresh ?? this.fresh);
  @override
  AppGradients lerp(covariant AppGradients? other, double t) => other == null
      ? this
      : AppGradients(
          warm: LinearGradient.lerp(warm, other.warm, t)!,
          fresh: LinearGradient.lerp(fresh, other.fresh, t)!,
        );
}
