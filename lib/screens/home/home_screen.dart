// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:ecommerce_app/widgets/common/app_empty_state.dart';
import 'package:ecommerce_app/widgets/common/liquid_glass_style_effect.dart';
import 'package:ecommerce_app/widgets/skeleton_view/home_skeleton.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/product_provider.dart';
import '../../theme.dart';
import '../../widgets/product_card.dart';
import '../../app_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(seconds: 5),
      () {
        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });
      },
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 5) return 'Good night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';

    return 'Good night';
  }

  bool _isDesktop(BuildContext context) {
    return kIsWeb || MediaQuery.sizeOf(context).width >= 1024;
  }

  int _gridColumns(double width) {
    if (width >= 1400) return 5;
    if (width >= 1100) return 4;
    if (width >= 800) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(filteredProductListProvider);

    final categories = ref.watch(categoryListProvider);

    final selectedCategory = ref.watch(selectedCategoryProvider);

    final colors = AppColors.of(context);

    final screenWidth = MediaQuery.sizeOf(context).width;

    final isDesktop = _isDesktop(context);

    final crossAxisCount = _gridColumns(screenWidth);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: _isLoading
            ? const HomeSkeleton()
            : Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1400 : double.infinity,
                  ),
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    slivers: [
                      // =====================================================
                      // HEADER
                      // =====================================================

                      SliverToBoxAdapter(
                        child: _buildHeader(context),
                      ),

                      // =====================================================
                      // SEARCH
                      // =====================================================

                      SliverToBoxAdapter(
                        child: _buildSearch(context),
                      ),

                      // =====================================================
                      // PROMO
                      //
                      // Separate StatefulWidget.
                      // Category changes will NOT reset this.
                      // =====================================================

                      const SliverToBoxAdapter(
                        child: _PromoCarousel(),
                      ),

                      // =====================================================
                      // CATEGORIES
                      // =====================================================

                      SliverToBoxAdapter(
                        child: _buildCategories(
                          context,
                          categories,
                          selectedCategory,
                        ),
                      ),

                      // =====================================================
                      // PRODUCT HEADER
                      // =====================================================

                      SliverToBoxAdapter(
                        child: _buildProductsHeader(
                          context,
                          selectedCategory,
                        ),
                      ),

                      // =====================================================
                      // PRODUCTS
                      // =====================================================

                      products.isEmpty
                          ? const SliverFillRemaining(
                              hasScrollBody: false,
                              child: AppEmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No products found',
                                message: 'Try another search or category',
                              ),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                30,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: isDesktop ? 0.72 : 0.60,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final product = products[index];

                                    return _AnimatedProductItem(
                                      index: index,
                                      child: ProductCard(
                                        product: product,
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(
                                            AppRoutes.productDetail,
                                            arguments: product,
                                          );
                                        },
                                      ),
                                    );
                                  },
                                  childCount: products.length,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  Widget _buildHeader(BuildContext context) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        10,
        16,
        0,
      ),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.brand,
                        AppColors.brand.withOpacity(
                          0.70,
                        ),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand.withOpacity(
                          0.20,
                        ),
                        blurRadius: 12,
                        offset: const Offset(
                          0,
                          5,
                        ),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: AppText.label.copyWith(
                        color: colors.muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      'Alex Morgan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: colors.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          _HeaderGlassButton(
            icon: Icons.notifications_none_rounded,
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.notifications,
              );
            },
            showBadge: true,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SEARCH - IOS GLASS
  // ===========================================================================

  Widget _buildSearch(BuildContext context) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        20,
        16,
        0,
      ),
      child: LiquidGlassStyleEffect(
        radius: 18,
        blur: 24,
        child: SizedBox(
          height: 54,
          child: TextField(
            textInputAction: TextInputAction.search,
            style: AppText.body.copyWith(
              fontSize: 14,
              color: colors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'Search products, brands or categories',
              hintStyle: AppText.body.copyWith(
                fontSize: 13,
                color: colors.muted,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.muted,
                size: 22,
              ),
              suffixIcon: const Padding(
                padding: EdgeInsets.all(
                  8,
                ),
                child: _GlassSmallButton(
                  icon: Icons.tune_rounded,
                ),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 15,
              ),
            ),
            onChanged: (value) {
              ref
                  .read(
                    searchQueryProvider.notifier,
                  )
                  .state = value;
            },
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CATEGORIES - IOS GLASS
  // ===========================================================================

  Widget _buildCategories(
    BuildContext context,
    List<String> categories,
    String selectedCategory,
  ) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: SizedBox(
        height: 105,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final category = categories[index];

            final isSelected = category == selectedCategory;

            final icon = categoryIcons[category] ?? Icons.category_rounded;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ref
                    .read(
                      selectedCategoryProvider.notifier,
                    )
                    .state = category;
              },
              child: SizedBox(
                width: 68,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(
                        milliseconds: 300,
                      ),
                      curve: Curves.easeOutCubic,
                      width: isSelected ? 60 : 56,
                      height: isSelected ? 60 : 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          isSelected ? 20 : 18,
                        ),
                        gradient: isSelected
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.brand.withOpacity(
                                    0.90,
                                  ),
                                  AppColors.brand.withOpacity(
                                    0.55,
                                  ),
                                ],
                              )
                            : LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(
                                    0.10,
                                  ),
                                  Colors.white.withOpacity(
                                    0.035,
                                  ),
                                ],
                              ),
                        border: Border.all(
                          color: Colors.white.withOpacity(
                            isSelected ? 0.25 : 0.10,
                          ),
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: AppColors.brand.withOpacity(
                                0.28,
                              ),
                              blurRadius: 18,
                              spreadRadius: -4,
                              offset: const Offset(
                                0,
                                7,
                              ),
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                0.04,
                              ),
                              blurRadius: 8,
                              offset: const Offset(
                                0,
                                4,
                              ),
                            ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(
                          milliseconds: 220,
                        ),
                        transitionBuilder: (
                          child,
                          animation,
                        ) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Icon(
                          icon,
                          key: ValueKey(
                            '$category-$isSelected',
                          ),
                          color: isSelected ? Colors.white : AppColors.brand,
                          size: isSelected ? 25 : 23,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(
                        milliseconds: 220,
                      ),
                      style: AppText.label.copyWith(
                        color: isSelected ? colors.ink : colors.muted,
                        fontSize: 10.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w500,
                      ),
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // PRODUCT HEADER
  // ===========================================================================

  Widget _buildProductsHeader(
    BuildContext context,
    String selectedCategory,
  ) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        22,
        16,
        14,
      ),
      child: Row(
        children: [
          const _GlassSmallButton(
            icon: Icons.bolt_rounded,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedCategory == 'All'
                      ? 'Popular right now'
                      : selectedCategory,
                  style: AppText.heading.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(
                  height: 2,
                ),
                Text(
                  'Top picks for you',
                  style: AppText.label.copyWith(
                    color: colors.muted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              final products = ref.read(
                filteredProductListProvider,
              );

              Navigator.of(context).pushNamed(
                AppRoutes.seeAll,
                arguments: SeeAllArgs(
                  title: selectedCategory == 'All'
                      ? 'Popular right now'
                      : selectedCategory,
                  products: products,
                ),
              );
            },
            child: Row(
              children: [
                Text(
                  'See all',
                  style: AppText.label.copyWith(
                    color: AppColors.brand,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(
                  width: 2,
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.brand,
                  size: 18,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SMALL GLASS BUTTON
// =============================================================================

class _GlassSmallButton extends StatelessWidget {
  final IconData icon;
  final double size;

  const _GlassSmallButton({
    required this.icon,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassStyleEffect(
      radius: 11,
      blur: 18,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: 19,
          color: AppColors.brand,
        ),
      ),
    );
  }
}

// =============================================================================
// HEADER GLASS BUTTON
// =============================================================================

class _HeaderGlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;

  const _HeaderGlassButton({
    required this.icon,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          LiquidGlassStyleEffect(
            radius: 15,
            blur: 22,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                icon,
                color: AppColors.of(
                  context,
                ).ink,
                size: 22,
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              top: 7,
              right: 7,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(
                      0.7,
                    ),
                    width: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
// PROMO DATA
// =============================================================================

class _PromoData {
  final String imageUrl;

  const _PromoData({
    required this.imageUrl,
  });
}
class _PromoCarousel extends StatefulWidget {
  const _PromoCarousel();

  @override
  State<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<_PromoCarousel> {
  late final PageController _controller;

  Timer? _timer;

  int _currentPage = 1000;

  static const List<_PromoData> _promos = [
    _PromoData(
      imageUrl:
          'https://images.unsplash.com/photo-1607083206968-13611e3d76db?auto=format&fit=crop&w=1400&q=85',
    ),
    _PromoData(
      imageUrl:
          'https://images.unsplash.com/photo-1605902711622-cfb43c4437d1?auto=format&fit=crop&w=1400&q=85',
    ),
    _PromoData(
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=1400&q=85',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _controller = PageController(
      viewportFraction: 1.0,
      initialPage: _currentPage,
    );

    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(
      const Duration(
        milliseconds: 3500,
      ),
      (_) {
        if (!_controller.hasClients) {
          return;
        }

        _controller.nextPage(
          duration: const Duration(
            milliseconds: 650,
          ),
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      children: [
        const SizedBox(
          height: 20,
        ),

        // ===============================================================
        // PROMO IMAGE
        // ===============================================================

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              23,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 158,
              child: PageView.builder(
                controller: _controller,

                // IMPORTANT:
                // Never allow the image to paint outside.
                clipBehavior: Clip.hardEdge,

                physics: const BouncingScrollPhysics(),

                onPageChanged: (page) {
                  if (!mounted) {
                    return;
                  }

                  setState(() {
                    _currentPage = page;
                  });
                },

                itemBuilder: (
                  context,
                  index,
                ) {
                  final promo = _promos[index % _promos.length];

                  return _PromoBanner(
                    key: ValueKey(
                      index % _promos.length,
                    ),
                    data: promo,
                  );
                },
              ),
            ),
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        // ===============================================================
        // INDICATORS
        // ===============================================================

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _promos.length,
            (index) {
              final selected = index == (_currentPage % _promos.length);

              return AnimatedContainer(
                duration: const Duration(
                  milliseconds: 300,
                ),
                curve: Curves.easeOutCubic,
                width: selected ? 20 : 6,
                height: 5,
                margin: const EdgeInsets.symmetric(
                  horizontal: 3,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.brand
                      : colors.muted.withOpacity(
                          0.25,
                        ),
                  borderRadius: BorderRadius.circular(
                    10,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// PROMO BANNER
//
// IMAGE ONLY
// =============================================================================

class _PromoBanner extends StatelessWidget {
  final _PromoData data;

  const _PromoBanner({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        23,
      ),
      child: Image.network(
        data.imageUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (
          context,
          child,
          loadingProgress,
        ) {
          if (loadingProgress == null) {
            return child;
          }

          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (
          context,
          error,
          stackTrace,
        ) {
          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 30,
            ),
          );
        },
      ),
    );
  }
}

// =============================================================================
// PRODUCT ANIMATION
// =============================================================================

class _AnimatedProductItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedProductItem({
    required this.index,
    required this.child,
  });

  @override
  State<_AnimatedProductItem> createState() => _AnimatedProductItemState();
}

class _AnimatedProductItemState extends State<_AnimatedProductItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _opacity;

  late final Animation<Offset> _slide;

  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: 400 +
            (widget.index.clamp(
                  0,
                  5,
                ) *
                50),
      ),
    );

    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _scale = Tween<double>(
      begin: 0.97,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(
      Duration(
        milliseconds: widget.index.clamp(
              0,
              6,
            ) *
            45,
      ),
      () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          child: widget.child,
        ),
      ),
    );
  }
}
