import 'package:ecommerce_app/core/widgets/discount_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_empty_state.dart';
import 'package:ecommerce_app/core/widgets/motion.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/web/widgets/site_footer.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:ecommerce_app/features/product/ui/product_shelf.dart';

class ExploreGallery extends ConsumerWidget {
  const ExploreGallery({super.key, required this.onSearch});

  final VoidCallback onSearch;

  void _openCategory(WidgetRef ref, String category) {
    ref.read(searchQueryProvider.notifier).state = '';
    ref.read(selectedCategoryProvider.notifier).state = category;
    ref.read(shellTabProvider.notifier).state = 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final products = ref.watch(productListProvider);
    final catalog = ref.watch(catalogProvider);
    final topBar = AppLayout.of(context) == ShellLayout.topBar;

    if (products.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: catalog.hasError && !catalog.isLoading
            ? AppEmptyState(
                icon: Icons.wifi_off_rounded,
                title: "Couldn't load products",
                message: 'Check your connection and try again.',
                buttonText: 'Try again',
                onButtonPressed: () => ref.invalidate(catalogProvider),
              )
            : const _GallerySkeleton(),
      );
    }

    final byRating = [...products]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final trending = byRating.take(5).toList();
    final deals = products.where((p) => p.hasDiscount).toList()
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    final topRated = byRating.take(10).toList();
    final categories = <String, List<Product>>{};
    for (final product in byRating) {
      categories.putIfAbsent(product.category, () => []).add(product);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(builder: (context, box) {
        final edge = box.maxWidth >= 740 ? 28.0 : 16.0;
        Widget section(Widget child, {double top = 0, double bottom = 0}) =>
            SliverToBoxAdapter(
              child: Center(
                child: SizedBox(
                  width: box.maxWidth.clamp(0, 1400).toDouble(),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(edge, top, edge, bottom),
                    child: child,
                  ),
                ),
              ),
            );
        Widget shelf(String title, List<Product> items, {Widget? trailing}) =>
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 36),
                    child: ProductShelf(
                      title: title,
                      products: items,
                      padding: EdgeInsets.symmetric(horizontal: edge),
                      trailing: trailing,
                    ),
                  ),
                ),
              ),
            );

        return CustomScrollView(
          slivers: [
            section(_Hero(onSearch: onSearch), top: 28),
            section(_SectionTitle('Trending now', colors: colors), top: 32),
            section(_TrendingMosaic(products: trending), top: 14),
            section(_SectionTitle('Shop by category', colors: colors), top: 40),
            section(
              _CategoryGrid(
                categories: categories,
                onOpen: (category) => _openCategory(ref, category),
              ),
              top: 14,
            ),
            if (deals.isNotEmpty)
              shelf(
                "Today's deals",
                deals,
                trailing: TextButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.seeAll,
                    arguments:
                        SeeAllArgs(title: "Today's deals", products: deals),
                  ),
                  iconAlignment: IconAlignment.end,
                  style: TextButton.styleFrom(foregroundColor: colors.ink),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('See all'),
                ),
              ),
            shelf('Top rated', topRated),
            SliverToBoxAdapter(
              child:
                  SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom),
            ),
            if (topBar)
              SliverToBoxAdapter(
                child: SiteFooter(
                  onCategory: (category) => _openCategory(ref, category),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Explore',
            style: AppText.heading.copyWith(
                color: colors.ink,
                fontSize: 34,
                height: 1.05,
                letterSpacing: -0.8)),
        const SizedBox(height: 6),
        Text(
            'Find something new: trending picks, deals and top-rated favorites.',
            style: AppText.body.copyWith(color: colors.muted, fontSize: 15)),
      ],
    );
    final search = Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.line),
      ),
      child: InkWell(
        onTap: onSearch,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: colors.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Search the store',
                    style: AppText.body
                        .copyWith(color: colors.muted, fontSize: 15)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.brandDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Search',
                    style: AppText.label
                        .copyWith(color: Colors.white, fontSize: 12.5)),
              ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= 860) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(flex: 6, child: title),
            const SizedBox(width: 32),
            Expanded(flex: 5, child: search),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [title, const SizedBox(height: 18), search],
      );
    });
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.colors});

  final String text;
  final AppThemeColors colors;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: AppText.heading
            .copyWith(color: colors.ink, fontSize: 22, letterSpacing: -0.4));
  }
}

class _TrendingMosaic extends StatelessWidget {
  const _TrendingMosaic({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final hero = products.first;
    final rest = products.skip(1).take(4).toList();
    return LayoutBuilder(builder: (context, box) {
      const gap = 16.0;
      if (box.maxWidth >= 900) {
        const height = 460.0;
        return SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  flex: 5, child: _GalleryTile(product: hero, large: true)),
              const SizedBox(width: gap),
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    for (var row = 0; row < 2; row++) ...[
                      if (row > 0) const SizedBox(height: gap),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var col = 0; col < 2; col++) ...[
                              if (col > 0) const SizedBox(width: gap),
                              Expanded(
                                child: row * 2 + col < rest.length
                                    ? _GalleryTile(product: rest[row * 2 + col])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }
      final half = (box.maxWidth - gap) / 2;
      return Column(
        children: [
          SizedBox(
              height: 320, child: _GalleryTile(product: hero, large: true)),
          const SizedBox(height: gap),
          Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final product in rest)
                SizedBox(
                    width: half,
                    height: 210,
                    child: _GalleryTile(product: product)),
            ],
          ),
        ],
      );
    });
  }
}

class _GalleryTile extends StatefulWidget {
  const _GalleryTile({required this.product, this.large = false});

  final Product product;
  final bool large;

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final large = widget.large;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        button: true,
        label:
            '${product.name}, \$${product.discountedPrice.toStringAsFixed(2)}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => Navigator.of(context)
              .pushNamed(AppRoutes.productDetail, arguments: product),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(large ? 26 : 22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, box) => AnimatedScale(
                    scale: _hover ? 1.06 : 1,
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    child: Image.asset(
                      product.imageAsset,
                      fit: BoxFit.cover,
                      frameBuilder: loadingImageFrame,
                      cacheWidth: decodeWidth(context, box.maxWidth),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC000000)],
                      stops: [0.45, 1],
                    ),
                  ),
                ),
                if (product.hasDiscount)
                  Positioned(
                    top: 14,
                    left: 14,
                    child: DiscountBadge(
                        percent: product.discountPercent, fontSize: 12),
                  ),
                Positioned(
                  left: large ? 24 : 16,
                  right: large ? 24 : 16,
                  bottom: large ? 22 : 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(product.category.toUpperCase(),
                                style: AppText.label.copyWith(
                                    color: Colors.white70,
                                    letterSpacing: 1.1,
                                    fontSize: large ? 12 : 10.5)),
                            const SizedBox(height: 4),
                            Text(product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.heading.copyWith(
                                    color: Colors.white,
                                    height: 1.1,
                                    fontSize: large ? 30 : 17)),
                            const SizedBox(height: 6),
                            Text(
                                '\$${product.discountedPrice.toStringAsFixed(2)}',
                                style: AppText.body.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: large ? 18 : 14)),
                          ],
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _hover || large ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          width: large ? 46 : 38,
                          height: large ? 46 : 38,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_forward_rounded,
                              color: Colors.black87, size: large ? 22 : 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onOpen});

  final Map<String, List<Product>> categories;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      const gap = 14.0;
      final columns = box.maxWidth >= 1100
          ? 5
          : box.maxWidth >= 760
              ? 4
              : box.maxWidth >= 480
                  ? 3
                  : 2;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final entry in categories.entries)
            SizedBox(
              width: width,
              height: width * 0.78,
              child: _CategoryTile(
                name: entry.key,
                cover: entry.value.first,
                count: entry.value.length,
                onTap: () => onOpen(entry.key),
              ),
            ),
        ],
      );
    });
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.name,
    required this.cover,
    required this.count,
    required this.onTap,
  });

  final String name;
  final Product cover;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      child: Semantics(
        button: true,
        label: '$name, $count items',
        excludeSemantics: true,
        child: Material(
          clipBehavior: Clip.antiAlias,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, box) => Image.asset(
                    cover.imageAsset,
                    fit: BoxFit.cover,
                    frameBuilder: loadingImageFrame,
                    cacheWidth: decodeWidth(context, box.maxWidth),
                    excludeFromSemantics: true,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x14000000), Color(0xB3000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: AppText.heading.copyWith(
                              color: Colors.white, fontSize: 18, height: 1.1)),
                      Text('$count ${count == 1 ? 'item' : 'items'}',
                          style: AppText.body
                              .copyWith(color: Colors.white70, fontSize: 12.5)),
                    ],
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(categoryIcons[name] ?? Icons.category_outlined,
                        size: 18, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GallerySkeleton extends StatelessWidget {
  const _GallerySkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading products',
      liveRegion: true,
      child: LayoutBuilder(builder: (context, box) {
        final edge = box.maxWidth >= 740 ? 28.0 : 16.0;
        final wide = box.maxWidth >= 900;
        return Skeleton(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(edge, 28, edge, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 180, height: 34, radius: 10),
                const SizedBox(height: 10),
                const SkeletonBox(width: 320, height: 14, radius: 6),
                const SizedBox(height: 32),
                const SkeletonBox(width: 160, height: 22, radius: 8),
                const SizedBox(height: 14),
                SizedBox(
                  height: wide ? 460 : 320,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Expanded(flex: 5, child: SkeletonBox(radius: 26)),
                      if (wide) ...[
                        const SizedBox(width: 16),
                        const Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              Expanded(
                                child: Row(children: [
                                  Expanded(child: SkeletonBox(radius: 22)),
                                  SizedBox(width: 16),
                                  Expanded(child: SkeletonBox(radius: 22)),
                                ]),
                              ),
                              SizedBox(height: 16),
                              Expanded(
                                child: Row(children: [
                                  Expanded(child: SkeletonBox(radius: 22)),
                                  SizedBox(width: 16),
                                  Expanded(child: SkeletonBox(radius: 22)),
                                ]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
