// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'liquid_glass_style_effect.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool overlay;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.overlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ??
        (overlay
            ? Colors.black.withOpacity(0.30)
            : Colors.white);

    final icon = iconColor ??
        (overlay
            ? Colors.white
            : Colors.black87);

            

    return LiquidGlassStyleEffect(
      width: 40,
      height: 40,
      radius: 20,
      tintColor: bg,
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      child: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: icon,
        size: 18,
      ),
    );
  }
}