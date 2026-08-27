// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:ecommerce_app/app/theme/theme.dart';
import 'liquid_glass_style_effect.dart';

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const MenuTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return LiquidGlassStyleEffect(
      radius: 17,
      tintColor: colors.surface,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: colors.line.withOpacity(0.65),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.softBrand,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: AppColors.brand,
                  size: 21,
                ),
              ),
              title: Text(
                label,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: colors.ink,
                ),
              ),
              trailing: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colors.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.muted,
                  size: 19,
                ),
              ),
            ),
        ),
      ),
    );
  }
}