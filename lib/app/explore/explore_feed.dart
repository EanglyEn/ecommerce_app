// ignore_for_file: deprecated_member_use

import 'dart:ui';

import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/widgets/app_share.dart';
import 'package:ecommerce_app/features/product/ui/product_search.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:ecommerce_app/features/product/provider/product_api_provider.dart';
import 'package:ecommerce_app/features/product/model/product.dart';
import 'package:flutter/gestures.dart';
import 'package:ecommerce_app/core/widgets/skeleton.dart';
import 'package:ecommerce_app/core/widgets/discount_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/features/wishlist/provider/wishlist_provider.dart';
import 'package:ecommerce_app/core/theme/theme.dart';

class ExploreFeed extends ConsumerStatefulWidget {
  const ExploreFeed({super.key});

  @override
  ConsumerState<ExploreFeed> createState() => _ExploreFeedState();
}

class _ExploreFeedState extends ConsumerState<ExploreFeed> {
  late final PageController _pageController;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);

  void _handleSignal(PointerSignalEvent event, int count) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (resolved) =>
          _onWheel((resolved as PointerScrollEvent).scrollDelta.dy, count),
    );
  }

  void _onWheel(double dy, int count) {
    if (dy.abs() < 4) return;
    final now = DateTime.now();
    if (now.difference(_lastWheel) < const Duration(milliseconds: 450)) {
      return;
    }
    final target = (_currentIndex + (dy > 0 ? 1 : -1)).clamp(0, count - 1);
    if (target == _currentIndex) return;
    _lastWheel = now;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _openProduct(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.productDetail,
      arguments: product,
    );
  }

  Future<void> _showSearch(BuildContext context) =>
      openProductSearch(context, ref);

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productListProvider);

    if (products.isEmpty) {
      final catalog = ref.watch(catalogProvider);
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: catalog.isLoading
              ? const _ExploreSkeleton()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      catalog.hasError
                          ? "Couldn't load products"
                          : 'No products',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    if (catalog.hasError) ...[
                      const SizedBox(height: 14),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          minimumSize: const Size(140, 44),
                        ),
                        onPressed: () => ref.invalidate(catalogProvider),
                        child: const Text('Try again'),
                      ),
                    ],
                  ],
                ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            onPageChanged: (index) {
              if (!mounted) return;

              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final product = products[index];

              return Listener(
                key: ValueKey(product.id),
                onPointerSignal: (event) =>
                    _handleSignal(event, products.length),
                child: _ExploreProductPage(
                  product: product,
                  isActive: index == _currentIndex,
                  onOpenProduct: () {
                    _openProduct(product);
                  },
                ),
              );
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  8,
                  18,
                  0,
                ),
                child: Row(
                  children: [
                    const Text(
                      'Explore',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    _GlassIconButton(
                      icon: Icons.search_rounded,
                      onTap: () {
                        _showSearch(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: MediaQuery.sizeOf(context).height * 0.42,
            child: IgnorePointer(
              child: Column(
                children: List.generate(
                  products.length,
                  (index) {
                    final selected = index == _currentIndex;

                    return AnimatedContainer(
                      duration: const Duration(
                        milliseconds: 220,
                      ),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(
                        vertical: 3,
                      ),
                      width: 3,
                      height: selected ? 18 : 5,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreProductPage extends StatelessWidget {
  final Product product;
  final bool isActive;
  final VoidCallback onOpenProduct;

  const _ExploreProductPage({
    required this.product,
    required this.isActive,
    required this.onOpenProduct,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpenProduct,
            child: Hero(
              tag: 'product-image-${product.id}',
              child: Image.asset(
                product.imageAsset,
                frameBuilder: loadingImageFrameOnDark,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Container(
                    color: Colors.black,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white54,
                      size: 45,
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.45),
                      Colors.transparent,
                      Colors.black.withOpacity(0.30),
                      Colors.black.withOpacity(0.88),
                    ],
                    stops: const [
                      0.0,
                      0.2,
                      0.42,
                      0.8,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 125,
            child: _ExploreActions(
              product: product,
              onOpenProduct: onOpenProduct,
            ),
          ),
          Positioned(
            left: 18,
            right: 82,
            bottom: 110,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _ProductInformation(
                  product: product,
                  onTap: onOpenProduct,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductInformation extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductInformation({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: Text(
              product.category,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onTap,
          child: Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withOpacity(0.86),
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: Colors.amber,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              product.rating.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Colors.white54,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              product.category,
              style: TextStyle(
                color: Colors.white.withOpacity(0.70),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '\$${product.discountedPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            if (product.hasDiscount) ...[
              const SizedBox(width: 8),
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.60),
                  fontSize: 13,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.white54,
                ),
              ),
              const SizedBox(width: 8),
              DiscountBadge(percent: product.discountPercent, fontSize: 10.5),
            ],
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View product',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExploreActions extends ConsumerWidget {
  final Product product;
  final VoidCallback onOpenProduct;

  const _ExploreActions({
    required this.product,
    required this.onOpenProduct,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(
      wishlistProvider.select(
        (wishlist) => wishlist.any((p) => p.id == product.id),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          label: 'Like',
          active: liked,
          onTap: () {
            ref.read(wishlistProvider.notifier).toggle(product);
          },
        ),
        const SizedBox(height: 15),
        _ActionButton(
          icon: Icons.share_rounded,
          label: 'Share',
          onTap: () {
            AppShare.imageWithDetails(
              assetPath: product.imageAsset,
              title: product.name,
              description: product.description,
              subject: product.name,
              fileName: '${product.id}.jpg',
            );
          },
        ),
        const SizedBox(height: 15),
        _ActionButton(
          icon: Icons.shopping_bag_rounded,
          label: 'Shop',
          onTap: onOpenProduct,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 10,
                sigmaY: 10,
              ),
              child: AnimatedContainer(
                duration: const Duration(
                  milliseconds: 180,
                ),
                curve: Curves.easeOut,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      active ? AppColors.brand : Colors.black.withOpacity(0.28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.22),
                  ),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 12,
            sigmaY: 12,
          ),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.25),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.18),
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreSkeleton extends StatelessWidget {
  const _ExploreSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading products',
      liveRegion: true,
      child: SizedBox.expand(
        child: Skeleton(
          onDark: true,
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(18, 12, 18, 0),
                    child: Row(
                      children: [
                        SkeletonBox(width: 96, height: 24, radius: 8),
                        Spacer(),
                        SkeletonBox(
                            width: 44, height: 44, shape: BoxShape.circle),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 125,
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      const SkeletonBox(
                          width: 46, height: 46, shape: BoxShape.circle),
                      const SizedBox(height: 22),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 18,
                right: 82,
                bottom: 110,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 86, height: 24, radius: 20),
                        SizedBox(height: 14),
                        SkeletonBox(width: 230, height: 26, radius: 8),
                        SizedBox(height: 12),
                        SkeletonBox(
                            width: double.infinity, height: 12, radius: 6),
                        SizedBox(height: 7),
                        SkeletonBox(width: 200, height: 12, radius: 6),
                        SizedBox(height: 16),
                        SkeletonBox(width: 120, height: 26, radius: 8),
                        SizedBox(height: 18),
                        SkeletonBox(
                            width: double.infinity, height: 50, radius: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
