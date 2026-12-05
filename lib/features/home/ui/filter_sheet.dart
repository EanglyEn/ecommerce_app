import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecommerce_app/core/theme/theme.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';

class FilterButton extends ConsumerWidget {
  const FilterButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final count = ref.watch(
        productFiltersProvider.select((filters) => filters.activeCount));
    final active = count > 0;
    return IconButton(
      tooltip: 'Sort and filter',
      style: IconButton.styleFrom(
        backgroundColor: active ? AppColors.brandDark : colors.surface,
        foregroundColor: active ? Colors.white : colors.ink,
        side: BorderSide(color: active ? AppColors.brandDark : colors.line),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () => showProductFilterSheet(context),
      icon: Badge(
        isLabelVisible: active,
        label: Text('$count'),
        backgroundColor: Colors.white,
        textColor: AppColors.brandDark,
        child: const Icon(Icons.tune_rounded),
      ),
    );
  }
}

Future<void> showProductFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final filters = ref.watch(productFiltersProvider);
    final range = ref.watch(catalogPriceRangeProvider);
    final results = ref.watch(filteredProductListProvider).length;
    final notifier = ref.read(productFiltersProvider.notifier);
    void update(ProductFilters next) => notifier.state = next;

    final low = (filters.minPrice ?? range.start).clamp(range.start, range.end);
    final high = (filters.maxPrice ?? range.end).clamp(low, range.end);
    final canSlide = range.end > range.start;

    final title = AppText.heading.copyWith(
        fontSize: 15, fontWeight: FontWeight.w800, color: colors.ink);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Sort & filter',
                    style: AppText.heading.copyWith(
                        fontSize: 22, color: colors.ink, height: 1.1)),
              ),
              TextButton(
                onPressed: filters.activeCount == 0
                    ? null
                    : () => update(const ProductFilters()),
                style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Sort by', style: title),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sort in ProductSort.values)
                _Choice(
                  label: sort.label,
                  selected: filters.sort == sort,
                  onTap: () => update(filters.copyWith(sort: sort)),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: Text('Price', style: title)),
              Text(
                '\$${low.round()} – \$${high.round()}',
                style: AppText.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 14),
              ),
            ],
          ),
          if (canSlide)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.brand,
                inactiveTrackColor: colors.line,
                thumbColor: AppColors.brand,
                overlayColor: AppColors.brand.withValues(alpha: 0.12),
                trackHeight: 4,
              ),
              child: RangeSlider(
                min: range.start,
                max: range.end,
                values: RangeValues(low, high),
                onChanged: (values) => update(filters.copyWith(
                  minPrice: () =>
                      values.start <= range.start ? null : values.start,
                  maxPrice: () => values.end >= range.end ? null : values.end,
                )),
              ),
            ),
          const SizedBox(height: 12),
          Text('Rating', style: title),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final rating in const [0.0, 4.0, 4.5])
                _Choice(
                  label: rating == 0 ? 'Any' : '${rating.toStringAsFixed(1)}+',
                  icon: rating == 0 ? null : Icons.star_rounded,
                  selected: filters.minRating == rating,
                  onTap: () => update(filters.copyWith(minRating: rating)),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Material(
            color: colors.bg,
            borderRadius: BorderRadius.circular(16),
            child: SwitchListTile(
              value: filters.onSaleOnly,
              onChanged: (value) =>
                  update(filters.copyWith(onSaleOnly: value)),
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.brand,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text('On sale only',
                  style: AppText.body.copyWith(
                      color: colors.ink, fontWeight: FontWeight.w800)),
              subtitle: Text('Show discounted products',
                  style: AppText.body
                      .copyWith(color: colors.muted, fontSize: 12.5)),
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(results == 1
                ? 'Show 1 product'
                : 'Show $results products'),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final foreground = selected ? Colors.white : colors.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.brandDark : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? AppColors.brandDark : colors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon,
                      size: 16,
                      color: selected ? Colors.white : const Color(0xFFE09909)),
                  const SizedBox(width: 4),
                ],
                Text(label,
                    style: AppText.body.copyWith(
                        color: foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
