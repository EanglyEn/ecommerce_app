import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/theme/theme.dart';
import 'liquid_glass_style_effect.dart';

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 42,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return LiquidGlassStyleEffect(
      width: size,
      height: size,
      radius: size / 2,
      tintColor: backgroundColor ?? colors.surface,
      onTap: onPressed,
      child: Icon(
        icon,
        color: iconColor ?? colors.ink,
        size: iconSize,
      ),
    );
  }
}