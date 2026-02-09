import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "../../shared/cards/dish_card.dart";
import "../../shared/loaders/empty_state.dart";
import "../../shared/loaders/section_loader.dart";
import "../settings/settings_provider.dart";
import "recipe_list_provider.dart";

class NewRecipesScreen extends ConsumerWidget {
  const NewRecipesScreen({super.key, required this.onDishTap});

  final ValueChanged<String> onDishTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final searchQuery = ref.watch(recipeListSearchProvider);
    final selectedCuisine = ref.watch(recipeListSelectedCuisineProvider);
    final viewType = ref.watch(recipeListViewTypeProvider);
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;
    final recipes = ref.watch(filteredNewRecipesProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: scheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: visuals.brandGradient),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).copyWith(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t.get("newRecipes"),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Discover fresh & trending recipes",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: scheme.onPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Search & Filter Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search Field
                  TextField(
                    decoration: InputDecoration(
                      hintText: "Search recipes...",
                      hintStyle: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.outlineVariant),
                      prefixIcon: Icon(Icons.search, color: scheme.primary),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: scheme.primary),
                              onPressed: () =>
                                  ref
                                          .read(
                                            recipeListSearchProvider.notifier,
                                          )
                                          .state =
                                      "",
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) =>
                        ref.read(recipeListSearchProvider.notifier).state =
                            value,
                  ),
                  const SizedBox(height: 12),
                  // Filter & View Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: "All",
                                selected: selectedCuisine == null,
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        null,
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Italian",
                                selected: selectedCuisine == "Italian",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Italian",
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Asian",
                                selected: selectedCuisine == "Asian",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Asian",
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Mexican",
                                selected: selectedCuisine == "Mexican",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Mexican",
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // View Type Toggle
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _ViewToggleButton(
                              icon: Icons.grid_view,
                              isSelected: viewType == ViewType.grid,
                              onPressed: () =>
                                  ref
                                      .read(recipeListViewTypeProvider.notifier)
                                      .state = ViewType
                                      .grid,
                            ),
                            Container(
                              height: 24,
                              width: 1,
                              color: scheme.outlineVariant,
                            ),
                            _ViewToggleButton(
                              icon: Icons.list,
                              isSelected: viewType == ViewType.list,
                              onPressed: () =>
                                  ref
                                      .read(recipeListViewTypeProvider.notifier)
                                      .state = ViewType
                                      .list,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Content
          recipes.when(
            data: (items) {
              if (items.isEmpty) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: const EmptyState(),
                  ),
                );
              }

              if (viewType == ViewType.grid) {
                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final dish = items[index];
                      return _GridDishCard(
                        dish: dish,
                        languageCode: locale.languageCode,
                        visuals: visuals,
                        scheme: scheme,
                        onTap: () => onDishTap(dish.id),
                      );
                    }, childCount: items.length),
                  ),
                );
              } else {
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final dish = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: DishCard(
                        dish: dish,
                        languageCode: locale.languageCode,
                        onTap: () => onDishTap(dish.id),
                      ),
                    );
                  }, childCount: items.length),
                );
              }
            },
            loading: () => const SliverToBoxAdapter(child: SectionLoader()),
            error: (error, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text("Error: $error"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PopularDishesScreen extends ConsumerWidget {
  const PopularDishesScreen({super.key, required this.onDishTap});

  final ValueChanged<String> onDishTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final searchQuery = ref.watch(recipeListSearchProvider);
    final selectedCuisine = ref.watch(recipeListSelectedCuisineProvider);
    final viewType = ref.watch(recipeListViewTypeProvider);
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;
    final dishes = ref.watch(filteredPopularDishesProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: scheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: visuals.brandGradient),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).copyWith(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t.get("popular"),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Most loved & highly rated dishes",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: scheme.onPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Search & Filter Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search Field
                  TextField(
                    decoration: InputDecoration(
                      hintText: "Search dishes...",
                      hintStyle: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.outlineVariant),
                      prefixIcon: Icon(Icons.search, color: scheme.primary),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: scheme.primary),
                              onPressed: () =>
                                  ref
                                          .read(
                                            recipeListSearchProvider.notifier,
                                          )
                                          .state =
                                      "",
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) =>
                        ref.read(recipeListSearchProvider.notifier).state =
                            value,
                  ),
                  const SizedBox(height: 12),
                  // Filter & View Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: "All",
                                selected: selectedCuisine == null,
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        null,
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Italian",
                                selected: selectedCuisine == "Italian",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Italian",
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Asian",
                                selected: selectedCuisine == "Asian",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Asian",
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: "Mexican",
                                selected: selectedCuisine == "Mexican",
                                onSelected: () =>
                                    ref
                                            .read(
                                              recipeListSelectedCuisineProvider
                                                  .notifier,
                                            )
                                            .state =
                                        "Mexican",
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // View Type Toggle
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _ViewToggleButton(
                              icon: Icons.grid_view,
                              isSelected: viewType == ViewType.grid,
                              onPressed: () =>
                                  ref
                                      .read(recipeListViewTypeProvider.notifier)
                                      .state = ViewType
                                      .grid,
                            ),
                            Container(
                              height: 24,
                              width: 1,
                              color: scheme.outlineVariant,
                            ),
                            _ViewToggleButton(
                              icon: Icons.list,
                              isSelected: viewType == ViewType.list,
                              onPressed: () =>
                                  ref
                                      .read(recipeListViewTypeProvider.notifier)
                                      .state = ViewType
                                      .list,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Content
          dishes.when(
            data: (items) {
              if (items.isEmpty) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: const EmptyState(),
                  ),
                );
              }

              if (viewType == ViewType.grid) {
                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final dish = items[index];
                      return _GridDishCard(
                        dish: dish,
                        languageCode: locale.languageCode,
                        visuals: visuals,
                        scheme: scheme,
                        onTap: () => onDishTap(dish.id),
                      );
                    }, childCount: items.length),
                  ),
                );
              } else {
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final dish = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: DishCard(
                        dish: dish,
                        languageCode: locale.languageCode,
                        onTap: () => onDishTap(dish.id),
                      ),
                    );
                  }, childCount: items.length),
                );
              }
            },
            loading: () => const SliverToBoxAdapter(child: SectionLoader()),
            error: (error, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text("Error: $error"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      backgroundColor: scheme.surface,
      selectedColor: scheme.primary.withValues(alpha: 0.2),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? scheme.primary : scheme.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  const _ViewToggleButton({
    required this.icon,
    required this.isSelected,
    required this.onPressed,
  });

  final IconData icon;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _GridDishCard extends StatelessWidget {
  const _GridDishCard({
    required this.dish,
    required this.languageCode,
    required this.visuals,
    required this.scheme,
    required this.onTap,
  });

  final dynamic dish;
  final String languageCode;
  final AppVisuals visuals;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: visuals.shadowColor.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              if (dish.images.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: dish.images.first,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: scheme.surfaceContainerHigh),
                  errorWidget: (context, url, error) => Container(
                    color: scheme.surfaceContainerHigh,
                    child: Icon(Icons.fastfood, color: scheme.onSurfaceVariant),
                  ),
                )
              else
                Container(
                  color: scheme.surfaceContainerHigh,
                  child: Icon(Icons.fastfood, color: scheme.onSurfaceVariant),
                ),

              // Gradient Overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.6),
                    ],
                  ),
                ),
              ),

              // Info at Bottom
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.localizedName(languageCode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          "${dish.cookTime}min",
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
