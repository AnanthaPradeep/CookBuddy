import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "../../data/models/dish.dart";
import "../../shared/cards/dish_card.dart";
import "../../shared/loaders/empty_state.dart";
import "../../shared/loaders/section_loader.dart";
import "../../shared/widgets/section_header.dart";
import "../../shared/widgets/search_field.dart";
import "../settings/settings_provider.dart";
import "home_provider.dart";

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onDishTap});

  final ValueChanged<String> onDishTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final dishes = ref.watch(popularDishesProvider);
    final selectedCuisine = ref.watch(selectedCuisineProvider);
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;
    final isPremium = ref.watch(isPremiumProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(popularDishesProvider);
      },
      child: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          dishes.when(
            data: (items) {
              if (items.isEmpty) return const EmptyState();
              final cuisines =
                  items
                      .map((dish) => dish.cuisine)
                      .where((cuisine) => cuisine.trim().isNotEmpty)
                      .toSet()
                      .toList()
                    ..sort();
              final filteredItems = selectedCuisine == null
                  ? items
                  : items
                        .where((dish) => dish.cuisine == selectedCuisine)
                        .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderSection(
                    visuals: visuals,
                    scheme: scheme,
                    searchHint: t.get("search"),
                  ),
                  const SizedBox(height: 16),
                  if (!isPremium) const _PremiumBanner(),
                  if (!isPremium) const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "See All",
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        TextButton(
                          onPressed: () => context.push("/new-recipes"),
                          child: Text(
                            "See More",
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: scheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final label = index == 0
                            ? t.get("all")
                            : cuisines[index - 1];
                        final isSelected = index == 0
                            ? selectedCuisine == null
                            : selectedCuisine == label;
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (_) {
                            ref.read(selectedCuisineProvider.notifier).state =
                                index == 0 ? null : label;
                          },
                        );
                      },
                      separatorBuilder: (context, _) =>
                          const SizedBox(width: 8),
                      itemCount: cuisines.length + 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionHeader(title: t.get("newRecipes")),
                  _BannerCarousel(
                    dishes: filteredItems,
                    languageCode: locale.languageCode,
                    onTap: onDishTap,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t.get("popular"),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        TextButton(
                          onPressed: () => context.push("/popular-dishes"),
                          child: Text(
                            "See More",
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: scheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...filteredItems.map(
                    (dish) => DishCard(
                      dish: dish,
                      languageCode: locale.languageCode,
                      onTap: () => onDishTap(dish.id),
                    ),
                  ),
                ],
              );
            },
            loading: () => const SectionLoader(),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(err.toString()),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({
    required this.visuals,
    required this.scheme,
    required this.searchHint,
  });

  final AppVisuals visuals;
  final ColorScheme scheme;
  final String searchHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        gradient: visuals.brandGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
                      child: Icon(
                        Icons.person,
                        color: scheme.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Sumaniya Sultana",
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: scheme.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.add, color: scheme.onPrimary, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: scheme.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.notifications_none,
                        color: scheme.onPrimary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "Feeling hungry?",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "What are we cooking today?",
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: scheme.onPrimary),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: AppSearchField(hintText: searchHint)),
                const SizedBox(width: 12),
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.tune, color: scheme.onSurface),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visuals = context.appVisuals;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: visuals.shadowColor.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              top: 0,
              bottom: 0,
              child: Image.network(
                "https://images.unsplash.com/photo-1565299624946-b28f40a0ae38",
                width: 150,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 150,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Go to premium now!",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Cook with love, bring flavors of the world to your table.",
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                                height: 1.3,
                                fontSize: 11,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 34,
                          child: FilledButton(
                            onPressed: () {},
                            style: FilledButton.styleFrom(
                              backgroundColor: scheme.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                            child: Text(
                              "Start 5-day FREE Trial",
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCarousel extends StatelessWidget {
  const _BannerCarousel({
    required this.dishes,
    required this.languageCode,
    required this.onTap,
  });

  final List<Dish> dishes;
  final String languageCode;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;
    final items = dishes
        .where((dish) => dish.images.isNotEmpty)
        .take(5)
        .toList();
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 230,
      child: PageView.builder(
        itemCount: items.length,
        controller: PageController(viewportFraction: 0.88),
        itemBuilder: (context, index) {
          final dish = items[index];
          final imageUrl = dish.images.first;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: visuals.shadowColor.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: visuals.overlayGradient,
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: visuals.glassBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: visuals.glassBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dish.localizedName(languageCode),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _MetaPill(text: dish.cuisine),
                                const SizedBox(width: 8),
                                _MetaPill(text: "${dish.cookTime} min"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(onTap: () => onTap(dish.id)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final visuals = context.appVisuals;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: visuals.pillBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: visuals.pillBorder),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: visuals.pillTextColor),
      ),
    );
  }
}
