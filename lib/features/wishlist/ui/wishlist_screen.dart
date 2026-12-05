import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/core/widgets/app_back_button.dart';
import 'package:ecommerce_app/core/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/features/wishlist/provider/wishlist_provider.dart';
import 'package:ecommerce_app/features/product/ui/product_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // =============================================================
            // HEADER
            // =============================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                10,
                16,
                14,
              ),
              child: Row(
                children: [
                  const AppBackButton(
                    overlay: true,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Wishlist',
                    style: AppText.heading.copyWith(
                      color: colors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            // =============================================================
            // CONTENT
            // =============================================================
            Expanded(
              child: wishlist.isEmpty
                  ? AppEmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Your wishlist is empty',
                      message: 'Tap the heart on any product to save it here.',
                      buttonText: 'Discover products',
                      onButtonPressed: () => goShopping(context, ref),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        30,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.60,
                      ),
                      itemCount: wishlist.length,
                      itemBuilder: (context, index) {
                        final product = wishlist[index];

                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.productDetail,
                              arguments: product,
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
