import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/app/explore/explore_feed.dart';
import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/features/product/ui/product_search.dart';
import 'package:ecommerce_app/web/explore/explore_gallery.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (AppLayout.hasNavigationChrome(context)) {
      return ExploreGallery(onSearch: () => openProductSearch(context, ref));
    }
    return const ExploreFeed();
  }
}
