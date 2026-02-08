import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../shared/cards/dish_card.dart";
import "../../shared/loaders/section_loader.dart";
import "../../shared/widgets/section_header.dart";
import "../settings/settings_provider.dart";
import "region_provider.dart";
import "widgets/quick_filters_row.dart";
import "widgets/collapsible_section.dart";
import "widgets/trending_cuisines_row.dart";
import "widgets/recently_viewed_row.dart";

class RegionScreen extends ConsumerWidget {
  const RegionScreen({super.key, required this.onDishTap});

  final ValueChanged<String> onDishTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);

    final regions = ref.watch(regionsProvider);
    final countries = ref.watch(countriesProvider);
    final cuisines = ref.watch(cuisinesProvider);
    final dishes = ref.watch(cuisineDishesProvider);
    final sectionTitles = ref.watch(sectionTitlesProvider);
    final selectedRegion = ref.watch(selectedRegionProvider);
    final selectedCountry = ref.watch(selectedCountryProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Quick Filters Row
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Find what you want",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const QuickFiltersRow(),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Trending Cuisines Section (Phase 2a)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: TrendingCuisinesRow(height: 200),
        ),
        const SizedBox(height: 16),

        // Recently Viewed Section (Phase 3)
        const RecentlyViewedRow(height: 140),
        const SizedBox(height: 16),

        // Regions Section
        SectionHeader(title: sectionTitles.region),
        regions.when(
          data: (items) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: items
                      .map(
                        (item) => ChoiceChip(
                          label: Text(item.name),
                          selected: selectedRegion?.id == item.id,
                          onSelected: (_) {
                            ref.read(selectedRegionProvider.notifier).state =
                                item;
                            ref.read(selectedCountryProvider.notifier).state =
                                null;
                            ref.read(selectedCuisineProvider.notifier).state =
                                null;
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          loading: () => const SectionLoader(height: 60),
          error: (err, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(err.toString()),
          ),
        ),

        // Countries Section - Collapsible (unless region selected)
        CollapsibleTaxonomySection(
          title: sectionTitles.country,
          initialExpanded: selectedRegion != null,
          onExpandedChange: (_) {},
          children: [
            countries.when(
              data: (items) {
                if (items.isEmpty) {
                  return [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          selectedRegion == null
                              ? "Select a region to view countries"
                              : "No countries available",
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ),
                  ];
                }
                return items
                    .map(
                      (item) => ChoiceChip(
                        label: Text(item.name),
                        selected: selectedCountry?.id == item.id,
                        onSelected: (_) {
                          ref.read(selectedCountryProvider.notifier).state =
                              item;
                          ref.read(selectedCuisineProvider.notifier).state =
                              null;
                        },
                      ),
                    )
                    .toList();
              },
              loading: () => [const SectionLoader(height: 40)],
              error: (err, _) => [Center(child: Text(err.toString()))],
            ),
          ].expand((e) => e).toList(),
        ),

        // Cuisines Section - Collapsible (unless country selected)
        CollapsibleTaxonomySection(
          title: sectionTitles.cuisine,
          initialExpanded: selectedCountry != null,
          onExpandedChange: (_) {},
          children: [
            cuisines.when(
              data: (items) {
                if (items.isEmpty) {
                  return [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          selectedCountry == null
                              ? "Select a country to view cuisines"
                              : "No cuisines available",
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ),
                  ];
                }
                return items
                    .map(
                      (item) => ChoiceChip(
                        label: Text(item.name),
                        selected:
                            ref.watch(selectedCuisineProvider)?.id == item.id,
                        onSelected: (_) {
                          ref.read(selectedCuisineProvider.notifier).state =
                              item;
                        },
                      ),
                    )
                    .toList();
              },
              loading: () => [const SectionLoader(height: 40)],
              error: (err, _) => [Center(child: Text(err.toString()))],
            ),
          ].expand((e) => e).toList(),
        ),

        // Popular Section with Context-Aware Title
        SectionHeader(title: sectionTitles.popularContext),
        dishes.when(
          data: (items) {
            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.restaurant_menu,
                      size: 64,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No dishes available",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ref.watch(selectedCuisineProvider) == null
                          ? "Select a cuisine to see popular dishes"
                          : "Popular recipes will appear here soon",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: items
                  .map(
                    (dish) => DishCard(
                      dish: dish,
                      languageCode: locale.languageCode,
                      onTap: () => onDishTap(dish.id),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const SectionLoader(),
          error: (err, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(err.toString()),
          ),
        ),
      ],
    );
  }
}
