import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/theme/theme.dart';

class DiscountBadge extends StatelessWidget {
  const DiscountBadge({
    super.key,
    required this.percent,
    this.fontSize = 11,
    this.prefix = '-',
    this.suffix = '%',
  });

  const DiscountBadge.save(
      {super.key, required this.percent, this.fontSize = 12.5})
      : prefix = 'Save ',
        suffix = '%';

  final int percent;
  final double fontSize;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: fontSize * 0.75, vertical: fontSize * 0.25),
        child: Text(
          '$prefix$percent$suffix',
          style: AppText.label.copyWith(
            color: Colors.white,
            fontSize: fontSize,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
