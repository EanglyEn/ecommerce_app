import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/theme/theme.dart';

class AnimatedGlassBackground extends StatelessWidget {
  final Widget child;

  const AnimatedGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget glow(Alignment center, Color color, double alpha, double radius) {
      return Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: [
                color.withValues(alpha: alpha),
                color.withValues(alpha: alpha * 0.35),
                color.withValues(alpha: 0),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: ColoredBox(
        color: colors.bg,
        child: Stack(
          fit: StackFit.expand,
          children: [
            glow(const Alignment(1.05, -1.1), AppColors.brand,
                dark ? 0.20 : 0.15, 1.15),
            glow(const Alignment(-1.1, 0.45), AppColors.add,
                dark ? 0.16 : 0.09, 1.05),
            glow(const Alignment(0.35, 1.25), AppColors.amber,
                dark ? 0.08 : 0.07, 0.9),
            child,
          ],
        ),
      ),
    );
  }
}
