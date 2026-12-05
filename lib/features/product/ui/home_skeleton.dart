import 'package:flutter/material.dart';

import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/features/product/ui/product_skeleton.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final sidebar = AppLayout.hasNavigationChrome(context);
    final topBar = AppLayout.of(context) == ShellLayout.topBar;
    return Semantics(
      label: 'Loading products',
      liveRegion: true,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 740;
            final edge = wide ? 28.0 : 16.0;
            final width = constraints.maxWidth - edge * 2;
            final columns = width >= 1210
                ? 5
                : width >= 900
                    ? 4
                    : width >= 610
                        ? 3
                        : 2;
            final gap = wide ? 18.0 : 12.0;
            final tileWidth = (width - gap * (columns - 1)) / columns;
            final scaledText = MediaQuery.textScalerOf(context).scale(14) / 14;
            final tileHeight =
                tileWidth * 0.98 + 108 * scaledText.clamp(1.0, 2.5);

            final brand = Row(children: [
              if (!sidebar) ...[
                const SkeletonBox(width: 42, height: 42, radius: 12),
                const SizedBox(width: 11),
              ],
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 130, height: 18, radius: 7),
                  SizedBox(height: 7),
                  SkeletonBox(width: 90, height: 10, radius: 5),
                ],
              ),
            ]);
            const search = Row(children: [
              Expanded(child: SkeletonBox(height: 48, radius: 16)),
              SizedBox(width: 10),
              SkeletonBox(width: 48, height: 48, radius: 16),
            ]);

            return Skeleton(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(edge, wide ? 24 : 14, edge, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(flex: 4, child: brand),
                      if (wide) ...[
                        const SizedBox(width: 18),
                        const Expanded(flex: 5, child: search),
                      ],
                      if (!topBar) ...[
                        const SizedBox(width: 12),
                        const SkeletonBox(width: 46, height: 46, radius: 14),
                      ],
                    ]),
                    if (!wide) ...[const SizedBox(height: 12), search],
                    SizedBox(height: wide ? 22 : 16),
                    SkeletonBox(
                        height: wide ? 290 : 190, radius: wide ? 24 : 20),
                    SizedBox(height: wide ? 20 : 12),
                    SizedBox(
                      height: 40,
                      child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final chip in const <double>[
                              64,
                              118,
                              112,
                              92,
                              104,
                              88
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: SkeletonBox(
                                    width: chip, height: 40, radius: 14),
                              ),
                          ]),
                    ),
                    SizedBox(height: wide ? 26 : 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SkeletonBox(
                          width: wide ? 260 : 200, height: 22, radius: 8),
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: SkeletonBox(width: 60, height: 10, radius: 5),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var i = 0; i < columns * 2; i++)
                          SizedBox(
                            width: tileWidth,
                            height: tileHeight,
                            child: const ProductSkeleton(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
