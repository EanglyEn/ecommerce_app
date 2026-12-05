import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/core/widgets/discount_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/core/widgets/app_empty_state.dart';
import 'package:ecommerce_app/features/home/ui/filter_sheet.dart';
import 'package:ecommerce_app/web/widgets/site_footer.dart';
import 'package:ecommerce_app/features/product/provider/recently_viewed_provider.dart';
import 'package:ecommerce_app/features/product/ui/product_shelf.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/notification/provider/notification_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:ecommerce_app/features/product/ui/product_card.dart';
import 'package:ecommerce_app/features/product/ui/home_skeleton.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:ecommerce_app/core/widgets/app_snack_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _search;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  void _showCategory(String category) {
    _clearSearch();
    ref.read(selectedCategoryProvider.notifier).state = category;
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    }
  }

  void _clearFilters() {
    _clearSearch();
    ref.read(selectedCategoryProvider.notifier).state = 'All';
    ref.read(productFiltersProvider.notifier).state = const ProductFilters();
  }

  Future<void> _refresh() async {
    await ref.read(catalogProvider.notifier).refresh();
    if (!mounted) return;
    if (ref.read(catalogProvider).hasError) {
      AppSnackBar.error(context, "Couldn't refresh. Showing saved products.");
    }
  }

  void _openProduct(Product product) {
    Navigator.of(context)
        .pushNamed(AppRoutes.productDetail, arguments: product);
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 5 || hour >= 21) return 'Good night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final query = ref.watch(searchQueryProvider);
    final selected = ref.watch(selectedCategoryProvider);
    final categories = ref.watch(categoryListProvider);
    final products = ref.watch(filteredProductListProvider);
    final catalog = ref.watch(productListProvider);
    final recent = ref.watch(recentlyViewedProvider);
    final sort = ref.watch(productFiltersProvider.select((f) => f.sort));
    final filtering = query.trim().isNotEmpty ||
        selected != 'All' ||
        ref.watch(productFiltersProvider).narrowsResults;
    final user = ref.watch(authProvider);
    final unread = ref.watch(hasUnreadNotificationProvider);
    final heading = query.trim().isNotEmpty
        ? 'Search results'
        : selected == 'All'
            ? 'Shop the collection'
            : selected;
    final catalogState = ref.watch(catalogProvider);

    if (!catalogState.hasValue) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: catalogState.hasError
              ? AppEmptyState(
                  icon: Icons.wifi_off_rounded,
                  title: "Couldn't load products",
                  message: 'Check your connection and try again.',
                  buttonText: 'Try again',
                  onButtonPressed: () => ref.invalidate(catalogProvider),
                )
              : const HomeSkeleton(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth >= 740;
              final sidebar = AppLayout.hasNavigationChrome(context);
              final topBar = AppLayout.of(context) == ShellLayout.topBar;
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
              final scaledText =
                  MediaQuery.textScalerOf(context).scale(14) / 14;
              final tileHeight =
                  tileWidth * 0.98 + 108 * scaledText.clamp(1.0, 2.5);
              final search = TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                style: AppText.body.copyWith(fontSize: 15, color: colors.ink),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintText: 'Search products or categories',
                  hintStyle:
                      AppText.body.copyWith(fontSize: 14, color: colors.muted),
                  prefixIcon:
                      Icon(Icons.search_rounded, size: 22, color: colors.ink),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded, size: 19),
                        ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: AppColors.brand, width: 1.5),
                  ),
                ),
                onChanged: (value) =>
                    ref.read(searchQueryProvider.notifier).state = value,
              );
              final searchRow = Row(children: [
                Expanded(child: search),
                const SizedBox(width: 10),
                const FilterButton(),
              ]);
              final brand = Row(children: [
                if (!sidebar) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset('assets/branding/store-logo.png',
                        width: 42, height: 42, excludeFromSemantics: true),
                  ),
                  const SizedBox(width: 11),
                ],
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sidebar ? 'Storefront' : 'Eangly Store',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.heading.copyWith(
                            color: colors.ink,
                            fontSize: wide ? 29 : 22,
                            height: 1.05,
                            letterSpacing: -0.6)),
                    const SizedBox(height: 2),
                    Text(user == null ? _greeting : '$_greeting, ${user.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body
                            .copyWith(color: colors.muted, fontSize: 13)),
                  ],
                )),
              ]);
              final bell = IconButton(
                tooltip: 'Notifications',
                style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.ink,
                    side: BorderSide(color: colors.line),
                    minimumSize: const Size(46, 46)),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.notifications),
                icon: Badge(
                    isLabelVisible: unread,
                    backgroundColor: AppColors.brand,
                    child: const Icon(Icons.notifications_none_rounded)),
              );

              return RefreshIndicator(
                  color: AppColors.brand,
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding:
                            EdgeInsets.fromLTRB(edge, wide ? 24 : 14, edge, 0),
                        sliver: SliverToBoxAdapter(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                              Row(children: [
                                Expanded(flex: 4, child: brand),
                                if (wide) ...[
                                  const SizedBox(width: 18),
                                  Expanded(flex: 5, child: searchRow),
                                ],
                                if (!topBar) ...[
                                  const SizedBox(width: 12),
                                  bell,
                                ],
                              ]),
                              if (!wide) ...[
                                const SizedBox(height: 12),
                                searchRow
                              ],
                              if (!filtering && catalog.isNotEmpty) ...[
                                SizedBox(height: wide ? 22 : 16),
                                _ProductFeature(
                                    product: catalog.first,
                                    onOpen: () => _openProduct(catalog.first)),
                              ],
                            ])),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PinnedBar(
                          extent: (wide ? 20 : 12) +
                              10 +
                              40 * scaledText.clamp(1.0, 2.5),
                          color: colors.bg,
                          child: Padding(
                            padding: EdgeInsets.only(
                                top: wide ? 20 : 12, bottom: 10),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: edge),
                              child: Row(children: [
                                for (final category in categories)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 7),
                                    child: _CategoryButton(
                                      label: category,
                                      selected: selected == category,
                                      onTap: () => ref
                                          .read(
                                              selectedCategoryProvider.notifier)
                                          .state = category,
                                    ),
                                  ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                      if (!filtering && recent.isNotEmpty)
                        SliverPadding(
                          padding: EdgeInsets.only(
                              top: wide ? 8 : 4, bottom: wide ? 22 : 16),
                          sliver: SliverToBoxAdapter(
                            child: ProductShelf(
                              title: 'Recently viewed',
                              products: recent,
                              padding: EdgeInsets.symmetric(horizontal: edge),
                              trailing: TextButton(
                                style: TextButton.styleFrom(
                                    foregroundColor: colors.muted),
                                onPressed: () => ref
                                    .read(recentlyViewedIdsProvider.notifier)
                                    .clear(),
                                child: const Text('Clear'),
                              ),
                            ),
                          ),
                        ),
                      SliverPadding(
                        padding:
                            EdgeInsets.fromLTRB(edge, wide ? 8 : 2, edge, 7),
                        sliver: SliverToBoxAdapter(
                            child: Row(children: [
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(heading,
                                    style: AppText.heading.copyWith(
                                        fontSize: wide ? 28 : 22,
                                        letterSpacing: -0.5,
                                        color: colors.ink,
                                        height: 1.12)),
                                if (products.isNotEmpty)
                                  Text(
                                      '${products.length} ${products.length == 1 ? 'item' : 'items'}${sort == ProductSort.featured ? '' : ' · ${sort.label}'}',
                                      style: AppText.body.copyWith(
                                          fontSize: 12.5,
                                          color: colors.muted,
                                          fontWeight: FontWeight.w600)),
                              ])),
                          if (products.isNotEmpty)
                            TextButton(
                              style: TextButton.styleFrom(
                                  foregroundColor: colors.ink),
                              onPressed: () => Navigator.of(context).pushNamed(
                                  AppRoutes.seeAll,
                                  arguments: SeeAllArgs(
                                      title: heading, products: products)),
                              child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('See all'),
                                    SizedBox(width: 4),
                                    Icon(Icons.arrow_forward_rounded, size: 16),
                                  ]),
                            ),
                        ])),
                      ),
                      if (products.isEmpty)
                        SliverFillRemaining(
                            hasScrollBody: false,
                            child: AppEmptyState(
                                icon: Icons.search_off,
                                title: filtering
                                    ? 'No products found'
                                    : 'No products available',
                                buttonText: filtering ? 'Clear filters' : null,
                                onButtonPressed:
                                    filtering ? _clearFilters : null))
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(edge, 0, edge,
                              24 + MediaQuery.paddingOf(context).bottom),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: gap,
                                    mainAxisSpacing: gap,
                                    mainAxisExtent: tileHeight),
                            delegate: SliverChildBuilderDelegate(
                              (context, i) => ProductCard(
                                  product: products[i],
                                  onTap: () => _openProduct(products[i])),
                              childCount: products.length,
                            ),
                          ),
                        ),
                      if (topBar)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: SiteFooter(onCategory: _showCategory),
                          ),
                        ),
                    ],
                  ));
            }),
          ),
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final foreground = selected ? Colors.white : colors.ink;
    return Semantics(
        selected: selected,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(categoryIcons[label] ?? Icons.category_outlined, size: 16),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: foreground,
            backgroundColor: selected ? AppColors.brandDark : colors.surface,
            side:
                BorderSide(color: selected ? AppColors.brandDark : colors.line),
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            textStyle: AppText.body
                .copyWith(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ));
  }
}

class _ProductFeature extends StatelessWidget {
  const _ProductFeature({required this.product, required this.onOpen});
  final Product product;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    const paper = Color(0xFFFFE797);
    const ink = Color(0xFF282119);
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 650;
      final pad = wide ? 36.0 : 17.0;
      return ClipRRect(
        borderRadius: BorderRadius.circular(wide ? 24 : 20),
        child: ColoredBox(
            color: paper,
            child: Stack(children: [
              Positioned.fill(
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                          widthFactor: wide ? .57 : .55,
                          heightFactor: 1,
                          child: Image.asset(product.imageAsset,
                              frameBuilder: loadingImageFrame,
                              fit: BoxFit.cover,
                              alignment: const Alignment(.45, 0),
                              excludeFromSemantics: true)))),
              Positioned.fill(
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                paper,
                paper,
                paper.withValues(alpha: 0)
              ], stops: const [
                0,
                .41,
                .6
              ])))),
              Padding(
                padding: EdgeInsets.all(pad),
                child: SizedBox(
                  width: (box.maxWidth - 2 * pad) * (wide ? .51 : .55),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(product.category.toUpperCase(),
                                  style: AppText.label.copyWith(
                                      color: ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: wide ? 12 : 10,
                                      letterSpacing: 1.3)),
                              if (product.hasDiscount)
                                DiscountBadge(
                                    percent: product.discountPercent,
                                    fontSize: wide ? 12 : 10),
                            ]),
                        SizedBox(height: wide ? 12 : 7),
                        Text(product.name,
                            style: AppText.heading.copyWith(
                                color: ink,
                                height: 1.02,
                                letterSpacing: wide ? -1.6 : -0.8,
                                fontSize: wide ? 46 : 27,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                  '\$${product.discountedPrice.toStringAsFixed(2)}',
                                  style: AppText.body.copyWith(
                                      fontSize: wide ? 19 : 15,
                                      fontWeight: FontWeight.w800,
                                      color: ink)),
                              if (product.hasDiscount)
                                Text('\$${product.price.toStringAsFixed(2)}',
                                    style: AppText.body.copyWith(
                                        fontSize: wide ? 14 : 12,
                                        color: ink.withValues(alpha: 0.6),
                                        decoration:
                                            TextDecoration.lineThrough)),
                            ]),
                        SizedBox(height: wide ? 16 : 10),
                        FilledButton.icon(
                          onPressed: onOpen,
                          iconAlignment: IconAlignment.end,
                          icon:
                              const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: const Text('Shop now'),
                          style: FilledButton.styleFrom(
                            backgroundColor: ink,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 8),
                            textStyle: AppText.body.copyWith(
                                fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ]),
                ),
              ),
            ])),
      );
    });
  }
}

class _PinnedBar extends SliverPersistentHeaderDelegate {
  _PinnedBar({required this.extent, required this.color, required this.child});
  final double extent;
  final Color color;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final colors = AppColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: overlapsContent ? color : color.withValues(alpha: 0),
        border: Border(
          bottom: BorderSide(
              color: overlapsContent ? colors.line : Colors.transparent,
              width: 1),
        ),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(_PinnedBar old) =>
      old.extent != extent || old.color != color || old.child != child;
}
