import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import 'package:ecommerce_app/core/theme/theme.dart';

class LiquidGlassStyleEffect extends StatelessWidget {
  final Widget child;
  final double blur;
  final double radius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color? tintColor;
  final bool animate;
  final VoidCallback? onTap;

  const LiquidGlassStyleEffect({
    super.key,
    required this.child,
    this.blur = 12,
    this.radius = 28,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.tintColor,
    this.animate = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>();
    final glassTint = tintColor ?? colors?.surface ?? Colors.white;
    final borderColor = colors?.line ?? Colors.white;

    return RepaintBoundary(
      child: LiquidGlassLens(
        style: LiquidGlassStyle(
          shape: LiquidGlassShape.continuousRoundedRectangle(
            cornerRadius: radius,
            borderWidth: 0.8,
            borderColor: borderColor.withValues(alpha: 0.72),
            lightIntensity: animate ? 1.0 : 0.72,
          ),
          appearance: LiquidGlassAppearance(
            color: glassTint.withValues(alpha: 0.12),
            saturation: 1.12,
            blur: LiquidGlassBlur(
              sigmaX: blur,
              sigmaY: blur,
            ),
          ),
          refraction: const LiquidGlassRefraction(
            distortion: 0.04,
            distortionWidth: 14,
            chromaticAberration: 0.001,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            splashColor: AppColors.brand.withValues(alpha: 0.16),
            highlightColor: AppColors.brand.withValues(alpha: 0.08),
            child: SizedBox(
              width: width,
              height: height,
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
