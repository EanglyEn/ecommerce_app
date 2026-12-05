import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';

class ProductSkeleton extends StatelessWidget {
  const ProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line),
      ),
      child: const Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(1),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                  child: SkeletonBox(width: double.infinity, radius: 0),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(11, 12, 11, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 58, height: 9, radius: 5),
                      Spacer(),
                      SkeletonBox(width: 26, height: 9, radius: 5),
                    ],
                  ),
                  SizedBox(height: 9),
                  SkeletonBox(width: double.infinity, height: 13, radius: 6),
                  SizedBox(height: 6),
                  SkeletonBox(width: 90, height: 13, radius: 6),
                  SizedBox(height: 14),
                  SkeletonBox(width: 64, height: 16, radius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
