import 'package:flutter/material.dart';

import 'package:ecommerce_app/app/theme/theme.dart';

/// Shifting diagonal gradient background — same four-color sweep used in
/// the CSS preview, for testing glass effects (specular highlights, blur)
/// against a moving colorful backdrop.
class AnimatedGlassBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;
  final Duration duration;

  const AnimatedGlassBackground({
    super.key,
    required this.child,
    this.colors,
    this.duration = const Duration(seconds: 12),
  });

  @override
  State<AnimatedGlassBackground> createState() =>
      _AnimatedGlassBackgroundState();
}

class _AnimatedGlassBackgroundState extends State<AnimatedGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColors = AppColors.of(context);
    final palette = widget.colors ?? [
      themeColors.bg,
      Color.alphaBlend(AppColors.brand.withValues(alpha: 0.10), themeColors.bg),
      Color.alphaBlend(AppColors.add.withValues(alpha: 0.08), themeColors.bg),
      themeColors.bg,
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final begin = Alignment.lerp(Alignment.topLeft, Alignment.bottomRight, t)!;
        final end = Alignment.lerp(Alignment.bottomRight, Alignment.topLeft, t)!;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: themeColors.bg,
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: palette,
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}